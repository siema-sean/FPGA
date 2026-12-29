import numpy as np
import matplotlib.pyplot as plt

from generate_coeffs import create_coefficients, plot_filter_response
from generate_signals import create_chirp_signal, plot_spectrogram

"""  
    The goal of this module is to compare the outputs of the FPGA with a simulated reference as a means to guarantee the correctness of the decimation filter implementation.

    The signal will be sampled at 200kHz, and then decimatied by a factor of 4.
    
    This yeilds a sampling frequency of 50kHz, with a nyquist frequency of 25kHz.

"""

fs = 200000  # Sampling frequency
M = 4        # Decimation factor

# Filter Coefficients

N = 200      # Number of filter taps
filter_fcutoff = 20000  # Cutoff frequency
filter_fstopband = 25000  # Stopband frequency
coefficients = create_coefficients(fs, N, filter_fcutoff, filter_fstopband)

# Signal

signal_duration = 5  
signal_start_freq = 20  
signal_end_freq = 95000  
signal = create_chirp_signal(fs, signal_duration, signal_start_freq, signal_end_freq)

# Reference Filter Response

reference_decimated_signal = np.convolve(signal, coefficients, mode='valid')[::M]

# Plotting

plot_spectrogram(signal, fs)

plot_spectrogram(reference_decimated_signal, fs/M, title='Spectrogram of Decimated Signal')

