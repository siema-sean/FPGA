from scipy.signal import remez, freqz
import matplotlib.pyplot as plt
import numpy as np

###############################################################################

fs = 200000 

coefficients = remez(
    200,
    [0, 20000, 25000, fs/2],
    [1, 0],
    weight=[1, 10],
    fs=fs
)

###############################################################################

def plot_filter_response(coefficients, fs):
    f, H = freqz(coefficients, fs=fs)

    plt.title('Frequency Response of Remez Filter')
    plt.plot(f, 20 * np.log10(abs(H)))
    plt.xlabel('Frequency (Hz)')
    plt.ylabel('Magnitude (dB)')
    plt.grid()
    plt.show()

def print_coefficients(coefficients):

    N = 15
    WIDTH = 16
    HEX_DIGITS = WIDTH // 4
    DECIMATION_FACTOR = 4

    # Check coefficient range
    if np.any(coefficients < -1.0) or np.any(coefficients >= 1.0):
        raise ValueError("Coefficients outside Q15 range")

    if len(coefficients) % DECIMATION_FACTOR != 0:
        raise ValueError("Coefficient count must be divisible by 4")

    # Split coefficients into four phases
    phases = [
        coefficients[phase::DECIMATION_FACTOR]
        for phase in range(DECIMATION_FACTOR)
    ]

    print(
        f"type coefficient_array is array "
        f"(0 to {len(phases[0])-1}) "
        f"of signed({WIDTH-1} downto 0);"
    )

    # Generate each phase
    for phase, phase_coefficients in enumerate(phases):

        # Convert floating-point coefficients to Q15
        fixed_coefficients = np.round(
            phase_coefficients * (2**N)
        ).astype(int)

        print(
            f"\nconstant PHASE_{phase}_COEFFICIENTS "
            f": coefficient_array := ("
        )

        for i, coefficient in enumerate(fixed_coefficients):

            hex_val = format(
                coefficient & ((1 << WIDTH) - 1),
                f'0{HEX_DIGITS}X'
            )

            comma = "," if i < len(fixed_coefficients)-1 else ""

            print(f'    {i} => x"{hex_val}"{comma}')

        print(");")


def create_coefficients(fs, N, fcuttoff, fstopoff):

    coefficients = remez(
        N,
        [0, fcuttoff, fstopoff, fs/2],
        [1, 0],
        weight=[1, 10],
        fs=fs
    )

    return coefficients

def return_coefficients(coefficients):
    return coefficients

# print("Minimum:", np.min(coefficients))
# print("Maximum:", np.max(coefficients))
# print("Maximum absolute:", np.max(np.abs(coefficients)))

# print("First coefficient:", coefficients[0])
# print("Middle coefficient:", coefficients[len(coefficients)//2])

# phases = [
#     coefficients[i::4]
#     for i in range(4)
# ]

# print(np.allclose(phases[0], phases[3][::-1]))
# print(np.allclose(phases[1], phases[2][::-1]))

print_coefficients(coefficients)
#plot_filter_response(coefficients, fs)
