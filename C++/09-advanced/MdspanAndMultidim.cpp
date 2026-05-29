/**
 * Demonstrates mdspan and Multidimensional Subscript (C++23)
 */

#include <iostream>
#include <mdspan>
#include <vector>

static void demonstrateMdspan() {
    std::cout << "--- std::mdspan ---\n";

    std::vector<int> data = {
        1, 2, 3,
        4, 5, 6,
        7, 8, 9
    };

    std::mdspan matrix(data.data(), 3, 3);

    std::cout << "3x3 matrix:\n";
    for (std::size_t i = 0; i < matrix.extent(0); ++i) {
        std::cout << "  ";
        for (std::size_t j = 0; j < matrix.extent(1); ++j) {
            std::cout << matrix[i, j] << ' ';
        }
        std::cout << '\n';
    }
}

static void demonstrateMultidimSubscript() {
    std::cout << "\n--- Multidimensional Subscript (C++23) ---\n";

    struct Matrix {
        std::vector<int> data;
        std::size_t rows, cols;

        int& operator[](std::size_t row, std::size_t col) {
            return data[row * cols + col];
        }

        int operator[](std::size_t row, std::size_t col) const {
            return data[row * cols + col];
        }
    };

    Matrix m{{1, 2, 3, 4, 5, 6}, 2, 3};
    std::cout << "m[0,1] = " << m[0, 1] << ", m[1,2] = " << m[1, 2] << '\n';
    m[1, 0] = 99;
    std::cout << "After m[1,0]=99: " << m[1, 0] << '\n';
}

static void demonstrateMdspanLayouts() {
    std::cout << "\n--- mdspan Layouts ---\n";
    std::cout << "layout_right: row-major (C-style, default)\n";
    std::cout << "layout_left:  column-major (Fortran-style)\n";
    std::cout << "layout_stride: custom strides\n";
}

static void demonstrateUseCases() {
    std::cout << "\n--- Use Cases ---\n";
    std::cout << "Numerical computing, image processing, game matrices\n";
    std::cout << "Interfacing with BLAS/LAPACK libraries\n";
    std::cout << "Multi-dimensional data without nested vectors\n";
}

int main() {
    std::cout << "=== mdspan and Multidim Subscript ===\n\n";
    demonstrateMdspan();
    demonstrateMultidimSubscript();
    demonstrateMdspanLayouts();
    demonstrateUseCases();
    return 0;
}
