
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

# Signed 16-bit Q15 values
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

# Convert signed Q15 values into unsigned 16-bit
# representations, then split into big-endian bytes.
test_data = bytearray()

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
        print(f"{value:6d}  ->  {value / 32768: .6f}")

    print("\nTransmitted bytes:")
    print(test_data.hex(" ").upper())

    # Send all bytes
    bytes_sent = ser.write(test_data)
    ser.flush()

    print(f"\nBytes sent: {bytes_sent}")

    # Receive the echoed bytes
    expected_bytes = len(test_data)
    received_data = ser.read(expected_bytes)

    print("\nReceived bytes:")
    print(received_data.hex(" ").upper())

    # ----------------------------------
    # Reconstruct Received Q15 Values
    # ----------------------------------

    received_values = []

    for i in range(0, len(received_data) - 1, 2):

        # Reconstruct big-endian 16-bit value
        value = (received_data[i] << 8) | received_data[i + 1]

        # Convert unsigned 16-bit to signed 16-bit
        if value >= 0x8000:
            value -= 0x10000

        received_values.append(value)

    # ----------------------------------
    # Compare Results
    # ----------------------------------

    print("\n----- TEST RESULTS -----")

    if received_data == test_data:
        print("SUCCESS: All Q15 values echoed correctly!")

    else:
        print("FAILURE: Received data differs.")

    for i, sent in enumerate(test_values):

        if i < len(received_values):

            received = received_values[i]

            status = "OK" if sent == received else "MISMATCH"

            print(
                f"Sample {i}: "
                f"Sent {sent:6d} ({sent / 32768: .6f}), "
                f"Received {received:6d} "
                f"({received / 32768: .6f}) "
                f"[{status}]"
            )

        else:
            print(
                f"Sample {i}: "
                f"Sent {sent:6d}, Received: MISSING"
            )

    if len(received_data) > expected_bytes:
        print("Unexpected additional bytes received.")

finally:
    ser.close()
    print("\nSerial connection closed.")
