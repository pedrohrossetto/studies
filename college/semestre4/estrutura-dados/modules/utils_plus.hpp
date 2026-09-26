#ifndef UTILS_HPP
#define UTILS_HPP

#include <iostream>
#include <cstdio>
#include <cstdlib>
#include <ctime>
#include <iomanip>

/**
 * @brief Limpa o buffer de entrada do cin de forma segura.
 * @details Remove qualquer caractere residual (como o '\n') que possa estragar o próximo getline.
 */
inline void descartar_ate_nova_linha() {
    int c;
    while ((c = std::cin.get()) != '\n' && c != EOF) {
        // descarta o caractere residual
    }
}

inline void limpar_buffer() {
    if (std::cin.bad()) {
        std::cin.clear();
    }
    if (std::cin.fail()) {
        std::cin.clear();
        descartar_ate_nova_linha();
    } else if (std::cin.rdbuf()->in_avail() > 0 || std::cin.peek() == '\n') {
        descartar_ate_nova_linha();
    }
}


/**
 * @brief Função de funcionalidade vazia.
 * @details nenhuma funcionalidade.
 */
inline void place_holder() {}

/**
 * @brief Aguarda o usuário pressionar ENTER antes de prosseguir.
 */
inline void pausar() {
    std::cout << "\nPressione ENTER para continuar...";
    limpar_buffer();
    std::cin.get();
}

/**
 * @brief Limpa o console de forma nativa e extremamente rápida no Windows.
 * @details Substitui o perigoso e lento 'system("cls")' usando a API do Windows.
 */

inline void limpar_tela() {
    // \033[H move o cursor para o canto superior esquerdo (0,0)
    // \033[J limpa a tela do cursor até o final do display
    printf("\033[H\033[J");
    fflush(stdout); // Garante que o comando seja enviado imediatamente para o terminal
}

/**
 * @brief Combina a pausa de tela e a limpeza subsequente de forma modular.
 */
inline void pausar_e_limpar() {
    pausar();
    limpar_tela();
}

/**
 * @brief Inverte uma string in-place (diretamente na memória).
 */
inline void inverteString(std::string &str) {
    size_t n = str.length();
    for (size_t i = 0; i < n / 2; ++i) {
        char temp = str[i];
        str[i] = str[n - i - 1];
        str[n - i - 1] = temp;
    }
}

/**
 * @brief Lê um número inteiro garantindo que o usuário não digite letras ou sujeira.
 * @details Loop eterno até que uma entrada estritamente numérica válida seja fornecida.
 */
inline int lerInteiroValido(const std::string& mensagem) {
    int valor;
    while (true) {
        std::cout << mensagem;
        if (std::cin >> valor) {
            limpar_buffer();
            return valor;
        }
        std::cout << "[ERRO] Entrada inválida. Digite apenas números inteiros.\n";
        std::cin.clear();
        descartar_ate_nova_linha();
    }
}

/**
 * @brief Inicializa o gerador de números aleatórios baseado no relógio do sistema.
 */
inline void inicializarAleatorio() {
    static bool inicializado = false;
    if (!inicializado) {
        std::srand(static_cast<unsigned int>(std::time(nullptr)));
        inicializado = true;
    }
}

/**
 * @brief Gera um número inteiro aleatório dentro de uma faixa inclusiva [min, max].
 */
inline int gerarAleatorio(int min, int max) {
    inicializarAleatorio();
    if (min > max) {
        int tmp = min;
        min = max;
        max = tmp;
    }
    return min + std::rand() % (max - min + 1);
}

/**
 * @brief Formata e exibe um valor float/double no formato de moeda (R$).
 */
inline void mostrarMoeda(double valor) {
    std::cout << "R$ " << std::fixed << std::setprecision(2) << valor;
}

/**
 * @brief Desenha uma linha divisória estilizada no console para organizar relatórios.
 */
inline void desenharLinha(char caractere = '-', int tamanho = 50) {
    for (int i = 0; i < tamanho; ++i) {
        std::cout << caractere;
    }
    std::cout << "\n";
}

#endif // UTILS_HPP
