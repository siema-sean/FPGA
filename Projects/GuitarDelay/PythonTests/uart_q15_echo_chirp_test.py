
import serial
import numpy as np


def float_to_q15(signal):
    """
    Convert floating-point samples in the range [-1, 1)
    into signed 16-bit Q15 integers.
    """
    signal = np.asarray(signal, dtype=np.float64)

    if not np.all(np.isfinite(signal)):
        raise ValueError("Signal contains NaN or infinite values.")

    clipped = np.clip(signal, -1.0, 32767 / 32768)

    clipping_count = np.count_nonzero(signal != clipped)

    q15 = np.rint(clipped * 32768).astype(np.int16)

    return q15, clipping_count


def q15_to_bytes(samples):
    """
    Convert signed Q15 integers into big-endian UART bytes.
    """
    samples = np.asarray(samples, dtype=np.int16)

    # Convert to unsigned 16-bit representation
    unsigned = samples.astype(np.uint16)

    high_bytes = (unsigned >> 8).astype(np.uint8)
    low_bytes = (unsigned & 0xFF).astype(np.uint8)

    # Interleave high and low bytes
    data = np.empty(len(samples) * 2, dtype=np.uint8)
    data[0::2] = high_bytes
    data[1::2] = low_bytes

    return data.tobytes()


def bytes_to_q15(data):
    """
    Convert big-endian UART bytes into signed Q15 integers.
    """
    if len(data) % 2 != 0:
        raise ValueError("Received an odd number of bytes.")

    unsigned = np.frombuffer(data, dtype='>u2')

    return unsigned.astype(np.int16)


def echo_q15_signal(
    signal,
    port="COM4",
    baud_rate=115200,
    timeout=5,
    chunk_samples=256
):
    """
    Send a floating-point signal to the FPGA using the Q15 packet
    protocol and receive the echoed samples.

    Packet format:
        FF AA             Alignment bytes
        COUNT_H COUNT_L  Number of samples
        DATA              Q15 samples, big-endian

    Returns:
        received_signal: Floating-point samples echoed by FPGA
        received_q15:    Signed 16-bit samples echoed by FPGA
    """

    # Convert signal to Q15
    q15_samples, clipping_count = float_to_q15(signal)

    total_samples = len(q15_samples)

    if total_samples == 0:
        raise ValueError("Cannot transmit an empty signal.")

    if not 1 <= chunk_samples <= 65535:
        raise ValueError("chunk_samples must be between 1 and 65535.")

    print(f"\nPreparing {total_samples} Q15 samples")
    print(f"Clipped samples: {clipping_count}")
    print(f"Packet size: {chunk_samples} samples maximum")

    received_chunks = []

    # Open serial connection
    try:
        ser = serial.Serial(
            port=port,
            baudrate=baud_rate,
            bytesize=serial.EIGHTBITS,
            parity=serial.PARITY_NONE,
            stopbits=serial.STOPBITS_ONE,
            timeout=timeout,
            write_timeout=timeout
        )

    except serial.SerialException as e:
        raise RuntimeError(f"Could not open serial port: {e}")

    try:
        # Allow connection to initialise
        import time
        time.sleep(0.2)

        ser.reset_input_buffer()

        # Transmit signal in packets
        for start in range(0, total_samples, chunk_samples):

            end = min(start + chunk_samples, total_samples)

            chunk = q15_samples[start:end]
            sample_count = len(chunk)

            # Construct packet header
            header = bytes([
                0xFF,
                0xAA,
                (sample_count >> 8) & 0xFF,
                sample_count & 0xFF
            ])

            # Convert Q15 samples to bytes
            payload = q15_to_bytes(chunk)

            packet = header + payload

            # Transmit packet
            ser.write(packet)
            ser.flush()

            # Receive echoed samples
            expected_bytes = sample_count * 2
            received_data = ser.read(expected_bytes)

            if len(received_data) != expected_bytes:
                raise RuntimeError(
                    f"Packet {start // chunk_samples}: "
                    f"Expected {expected_bytes} bytes, "
                    f"received {len(received_data)}."
                )

            received_chunk = bytes_to_q15(received_data)
            received_chunks.append(received_chunk)

            print(
                f"\rTransferred {end}/{total_samples} samples",
                end=""
            )

    finally:
        ser.close()

    print("\nUART transfer complete.")

    # Combine received packets
    received_q15 = np.concatenate(received_chunks)

    # Convert Q15 back into floating-point
    received_signal = received_q15.astype(np.float64) / 32768.0

    # Verify exact Q15 equality
    mismatches = np.count_nonzero(received_q15 != q15_samples)

    print("\n----- UART TEST RESULTS -----")
    print(f"Samples transmitted: {total_samples}")
    print(f"Samples received:    {len(received_q15)}")
    print(f"Mismatched samples:  {mismatches}")

    if mismatches == 0:
        print("SUCCESS: All Q15 samples echoed correctly!")
    else:
        print("FAILURE: Received samples differ from transmitted samples.")

    return received_signal, received_q15

from generate_coeffs import create_coefficients, plot_filter_response
from generate_signals import create_chirp_signal, plot_spectrogram

# ----------------------------------
# Configuration
# ----------------------------------

fs = 200000
M = 4

N = 200
filter_fcutoff = 20000
filter_fstopband = 25000

# ----------------------------------
# Filter Coefficients
# ----------------------------------

coefficients = create_coefficients(
    fs,
    N,
    filter_fcutoff,
    filter_fstopband
)

# ----------------------------------
# Generate Chirp
# ----------------------------------

signal_duration = 5
signal_start_freq = 20
signal_end_freq = 95000

signal = create_chirp_signal(
    fs,
    signal_duration,
    signal_start_freq,
    signal_end_freq
)

# ----------------------------------
# Transmit Chirp Through UART
# ----------------------------------

received_signal, received_q15 = echo_q15_signal(
    signal,
    port="COM4",
    baud_rate=115200,
    chunk_samples=256
)

error = signal - received_signal

print("\n----- SIGNAL COMPARISON -----")
print(f"Maximum absolute error: {np.max(np.abs(error)):.8f}")
print(f"Mean absolute error:    {np.mean(np.abs(error)):.8f}")