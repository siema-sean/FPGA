from scipy.signal import remez, freqz
import matplotlib.pyplot as plt
import numpy as np

###############################################################################

fs = 200000 

coefficients = remez(
    120,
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

    N = 15  # Fractional bits
    WIDTH = 16

    # Only retain first half of symmetric coefficients
    half_coefficients = coefficients[:len(coefficients)//2]

    # Convert floating-point coefficients to fixed-point
    fixed_coefficients = np.round(
        half_coefficients * (2**N)
    ).astype(int)

    print("type coefficient_array is array (0 to "
          f"{len(half_coefficients)-1}) of signed({WIDTH-1} downto 0);")

    print("\nconstant FIR_COEFFICIENTS : coefficient_array := (")

    for i, coefficient in enumerate(fixed_coefficients):

        binary = format(coefficient % (2**WIDTH), f'0{WIDTH}b')

        comma = "," if i < len(fixed_coefficients)-1 else ""

        print(f'    {i} => "{binary}"{comma}')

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

#print_coefficients(coefficients)
#plot_filter_response(coefficients, fs)
