import io
import queue
import wave
import logging

import numpy as np
import speech_recognition as sr
from openai import OpenAI

from sic_framework import SICComponentManager, SICConfMessage
from sic_framework.core.component_python2 import SICComponent
from sic_framework.core.connector import SICConnector
from sic_framework.core.message_python2 import AudioMessage, SICMessage, SICRequest


class WhisperConf(SICConfMessage):
    """
    Provide either an OpenAI key or a local model name to run Whisper locally.
    :param openai_key: Your secret OpenAI key.
    :param local_model: Local Whisper model name (e.g., 'tiny', 'base.en', 'small').
    """

    def __init__(self, openai_key=None, local_model="base.en"):
        super(SICConfMessage, self).__init__()
        self.openai_key = openai_key
        self.model = local_model


class GetTranscript(SICRequest):
    def __init__(self, timeout=None, phrase_time_limit=None):
        """
        Request to get a transcript.
        :param timeout: Maximum seconds to wait for input before timing out.
        :param phrase_time_limit: Maximum duration for recording a phrase.
        """
        super().__init__()
        self.timeout = timeout
        self.phrase_time_limit = phrase_time_limit


class Transcript(SICMessage):
    def __init__(self, transcript):
        super().__init__()
        self.transcript = transcript


class RemoteAudioDevice(sr.AudioSource):
    class Stream:
        def __init__(self):
            self.queue = queue.Queue()

        def clear(self):
            with self.queue.mutex:
                self.queue.queue.clear()

        def write(self, bytes):
            self.queue.put(bytes)

        def read(self, n_bytes):
            return self.queue.get()

    def __init__(self, sample_rate=16000, sample_width=2, chunk_size=4096):
        """
        Simulates a PyAudio device for use with the speech recognizer API.
        :param sample_rate: Audio sample rate in Hz.
        :param sample_width: Audio sample width in bytes (default: 2 for 16-bit audio).
        :param chunk_size: Size of audio chunks to be processed at a time.
        """
        self.SAMPLE_RATE = sample_rate
        self.SAMPLE_WIDTH = sample_width
        self.CHUNK = chunk_size
        self.stream = self.Stream()


class WhisperComponent(SICComponent):
    COMPONENT_STARTUP_TIMEOUT = 5

    def __init__(self, *args, **kwargs):
        super(WhisperComponent, self).__init__(*args, **kwargs)

        # Initialize logging
        self.logger = logging.getLogger(__name__)
        self.logger.setLevel(logging.INFO)

        # Initialize Whisper model or OpenAI client
        if self.params.openai_key:
            self.client = OpenAI(api_key=self.params.openai_key)

        # Initialize recognizer and audio source
        self.recognizer = sr.Recognizer()
        self.source = RemoteAudioDevice()
        self.parameters_are_inferred = False

    @staticmethod
    def get_inputs():
        return [AudioMessage, GetTranscript]

    @staticmethod
    def get_output():
        return Transcript

    @staticmethod
    def get_conf():
        return WhisperConf()

    def on_message(self, message):
        """
        Processes incoming audio messages to prepare for transcription.
        Infers parameters such as sample rate and chunk size if not already set.
        """
        if not self.parameters_are_inferred:
            self.source.SAMPLE_RATE = message.sample_rate
            self.source.CHUNK = max(min(len(message.waveform), self.source.CHUNK), 1024)
            self.parameters_are_inferred = True
            self.logger.info(
                f"Inferred sample rate: {self.source.SAMPLE_RATE}, chunk size: {self.source.CHUNK}"
            )

        self.source.stream.write(message.waveform)

    def on_request(self, request):
        """
        Handles transcription requests by recording and transcribing audio.
        Supports both local and OpenAI Whisper models.
        """
        self.source.stream.clear()
        self.logger.info("Listening for input...")
        try:
            audio = self.recognizer.listen(
                self.source,
                timeout=request.timeout,
                phrase_time_limit=request.phrase_time_limit,
            )
            self.logger.info("Transcribing...")

            transcript = ""
            no_speech_prob = 1.0

            if self.params.openai_key:
                # Use OpenAI Whisper API
                wav_data = io.BytesIO(audio.get_wav_data())
                wav_data.name = "SpeechRecognition_audio.wav"
                response = self.client.audio.transcriptions.create(
                    model="whisper-1",
                    file=wav_data,
                    response_format="verbose_json",
                )
                transcript = response.text
                no_speech_prob = np.mean(
                    [segment.no_speech_prob for segment in response.segments]
                )
                self.logger.info("Transcribed using OpenAI Whisper API")
            else:
                # Use local Whisper model
                response = self.recognizer.recognize_whisper(
                    audio, language="english", model=self.params.model, show_dict=True
                )
                transcript = response["text"]
                no_speech_prob = np.mean(
                    [segment["no_speech_prob"] for segment in response["segments"]]
                )
                self.logger.info("Transcribed using local Whisper model")

            if no_speech_prob > 0.5:
                self.logger.warning("High no-speech probability detected.")
                return Transcript("")

            self.logger.info(f"Transcript: {transcript.strip()}")
            return Transcript(transcript.strip())

        except sr.WaitTimeoutError:
            self.logger.error("Timeout while waiting for input.")
            return Transcript("Timeout: No speech detected.")
        except Exception as e:
            self.logger.error(f"Error during transcription: {e}")
            return Transcript("Error during transcription.")

class SICWhisper(SICConnector):
    component_class = WhisperComponent


def main():
    logging.basicConfig(level=logging.INFO)
    SICComponentManager([WhisperComponent])


if __name__ == "__main__":
    main()
