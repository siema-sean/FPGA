from scipy.signal import chirp
import matplotlib.pyplot as plt
import numpy as np

###############################################################################

fs = 200000  
duration = 5

t = np.arange(0, duration, 1/fs)

signal = chirp(
    t,
    f0=20,
    f1=95000,
    t1=duration,
    method='linear'
)

###############################################################################

def plot_signal(signal, fs):
    t = np.arange(len(signal)) / fs
    plt.plot(t, signal)
    plt.title('Chirp Signal')
    plt.xlabel('Time (s)')
    plt.ylabel('Amplitude')
    plt.grid()
    plt.show()

def plot_spectrogram(signal, fs, title='Spectrogram of Chirp Signal'):
    plt.specgram(signal, Fs=fs, NFFT=1024, noverlap=512)
    plt.title(title)
    plt.xlabel('Time (s)')
    plt.ylabel('Frequency (Hz)')
    plt.colorbar(label='Intensity (dB)')
    plt.show()

def create_chirp_signal(fs, duration, f0, f1):
    t = np.arange(0, duration, 1/fs)
    signal = chirp(
        t,
        f0=f0,
        f1=f1,
        t1=duration,
        method='linear'
    )
    return signal

#plot_signal(signal, fs)
#plot_spectrogram(signal, fs)