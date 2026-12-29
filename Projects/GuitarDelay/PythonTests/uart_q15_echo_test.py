
import serial
import time

# ----------------------------------
# UART Configuration
# ----------------------------------

PORT = "COM4"
BAUD_RATE = 115200
TIMEOUT = 2

# ----------------------------------
# Q15 Test Configuration
# ----------------------------------

ALIGNMENT_HIGH = 0xFF
ALIGNMENT_LOW = 0xAA

test_values = [
    0,
    16384,
    -16384,
    32767,
    -32768,
    8192,
    -8192,
    12345,
    -12345
]

# ----------------------------------
# Construct Packet
# ----------------------------------

test_data = bytearray()

# Alignment bytes
test_data.append(ALIGNMENT_HIGH)
test_data.append(ALIGNMENT_LOW)

# Number of Q15 samples (16-bit big-endian)
sample_count = len(test_values)

test_data.append((sample_count >> 8) & 0xFF)
test_data.append(sample_count & 0xFF)

# Q15 sample data (16-bit big-endian)
for value in test_values:

    unsigned_value = value & 0xFFFF

    test_data.append((unsigned_value >> 8) & 0xFF)
    test_data.append(unsigned_value & 0xFF)

# ----------------------------------
# Open Serial Connection
# ----------------------------------

try:
    ser = serial.Serial(
        port=PORT,
        baudrate=BAUD_RATE,
        bytesize=serial.EIGHTBITS,
        parity=serial.PARITY_NONE,
        stopbits=serial.STOPBITS_ONE,
        timeout=TIMEOUT
    )

    print(f"Connected to {PORT} at {BAUD_RATE} baud")

except serial.SerialException as e:
    print(f"Could not open serial port: {e}")
    raise SystemExit(1)

# ----------------------------------
# Q15 Echo Test
# ----------------------------------

try:

    time.sleep(0.2)
    ser.reset_input_buffer()

    print("\nSending Q15 values:")

    for value in test_values:
        print(f"{value:6d} -> {value / 32768: .6f}")

    print("\nTransmitted packet:")
    print(test_data.hex(" ").upper())

    # Send packet
    bytes_sent = ser.write(test_data)
    ser.flush()

    print(f"\nBytes sent: {bytes_sent}")

    # Receive only the echoed sample data
    expected_bytes = len(test_values) * 2
    received_data = ser.read(expected_bytes)

    print("\nReceived bytes:")
    print(received_data.hex(" ").upper())

    # ----------------------------------
    # Decode Received Q15 Values
    # ----------------------------------

    received_values = []

    for i in range(0, len(received_data) - 1, 2):

        value = (received_data[i] << 8) | received_data[i + 1]

        if value >= 0x8000:
            value -= 0x10000

        received_values.append(value)

    # ----------------------------------
    # Compare Results
    # ----------------------------------

    print("\n----- TEST RESULTS -----")

    if received_data == test_data[4:]:
        print("SUCCESS: All Q15 values echoed correctly!")

    else:
        print("FAILURE: Received data differs.")

    for i, sent in enumerate(test_values):

        if i < len(received_values):

            received = received_values[i]

            status = "OK" if sent == received else "MISMATCH"

            print(
                f"Sample {i}: "
                f"Sent {sent:6d}, "
                f"Received {received:6d} "
                f"[{status}]"
            )

        else:
            print(f"Sample {i}: Sent {sent:6d}, Received: MISSING")

finally:
    ser.close()
    print("\nSerial connection closed.")
