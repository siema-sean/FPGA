
import serial
import time

# ----------------------------------
# UART Configuration
# ----------------------------------

PORT = "COM4"          # Change to your FPGA's COM port
BAUD_RATE = 115200
TIMEOUT = 2            # Seconds

# ----------------------------------
# Test Configuration
# ----------------------------------

test_data = bytes([
    0x41,       # A
    0x42,       # B
    0x43,       # C
    0xFF,
    0x00,
    0x55,
    0xAA,
    0x12,
    0x34
])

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
# UART Echo Test
# ----------------------------------

try:

    # Allow connection to initialise
    time.sleep(0.2)

    # Clear any old received data
    ser.reset_input_buffer()

    print("\nSending:")
    print(test_data.hex(" ").upper())

    # Transmit bytes
    bytes_sent = ser.write(test_data)
    ser.flush()

    print(f"\nBytes sent: {bytes_sent}")

    # Receive echoed bytes
    received_data = ser.read(len(test_data))

    print("\nReceived:")
    print(received_data.hex(" ").upper())

    # ----------------------------------
    # Compare Results
    # ----------------------------------

    print("\n----- TEST RESULTS -----")

    if received_data == test_data:
        print("SUCCESS: All bytes echoed correctly!")

    else:
        print("FAILURE: Received data differs.")

        for i in range(len(test_data)):

            if i < len(received_data):

                sent = test_data[i]
                received = received_data[i]

                if sent == received:
                    status = "OK"
                else:
                    status = "MISMATCH"

                print(
                    f"Byte {i}: "
                    f"Sent 0x{sent:02X}, "
                    f"Received 0x{received:02X} "
                    f"[{status}]"
                )

            else:
                print(
                    f"Byte {i}: "
                    f"Sent 0x{test_data[i]:02X}, "
                    f"Received: MISSING"
                )

        if len(received_data) > len(test_data):
            print("Unexpected additional bytes received.")

finally:
    ser.close()
    print("\nSerial connection closed.")
