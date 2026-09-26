#ifndef _HPP_MENU_FUNCOES
#define _HPP_MENU_FUNCOES

#include <iostream>

// Substitui std::function<void()> para não depender da lib <functional>.
// Guarda qualquer callable (lambda, função, etc.) por meio de type erasure manual.
struct AcaoBase {
    virtual void chamar() = 0;
    virtual ~AcaoBase() {}
};

template<typename F>
struct AcaoImpl : AcaoBase {
    F f;
    AcaoImpl(const F& f) : f(f) {}
    void chamar() override { f(); }
};

struct MenuAcao {
    const char* nome;
    AcaoBase* executar;

    MenuAcao(const char* nome, AcaoBase* executar) : nome(nome), executar(executar) {}

    template<typename F>
    MenuAcao(const char* nome, F funcao) : nome(nome), executar(new AcaoImpl<F>(funcao)) {}
};

struct NodoMenu {
    MenuAcao acao;
    NodoMenu* proximo;
};

struct ListaMenuAcao {
    NodoMenu* cabeca;
    int tamanho;
};

inline ListaMenuAcao lista_criar() {
    ListaMenuAcao lista;
    lista.cabeca  = nullptr;
    lista.tamanho = 0;
    return lista;
}

inline void lista_adicionar(ListaMenuAcao& lista, MenuAcao acao) {
    NodoMenu* novo = new NodoMenu{acao, nullptr};

    if (lista.cabeca == nullptr) {
        lista.cabeca = novo;
    } else {
        NodoMenu* atual = lista.cabeca;
        while (atual->proximo != nullptr)
            atual = atual->proximo;
        atual->proximo = novo;
    }
    lista.tamanho++;
}

inline void menu_listar(const ListaMenuAcao& lista) {
    NodoMenu* atual = lista.cabeca;
    int i = 0;
    while (atual != nullptr) {
        std::cout << i << " - " << atual->acao.nome << "\n";
        atual = atual->proximo;
        i++;
    }
}

inline void menu_executar(const ListaMenuAcao& lista, int indice) {
    if (indice < 0 || indice >= lista.tamanho) {
        std::cout << "Índice fora da lista.\n";
        return;
    }
    NodoMenu* atual = lista.cabeca;
    for (int i = 0; i < indice; i++)
        atual = atual->proximo;
    atual->acao.executar->chamar();
}

inline void lista_liberar(ListaMenuAcao& lista) {
    NodoMenu* atual = lista.cabeca;
    while (atual != nullptr) {
        NodoMenu* proximo = atual->proximo;
        delete atual->acao.executar;
        delete atual;
        atual = proximo;
    }
    lista.cabeca  = nullptr;
    lista.tamanho = 0;
}

#endif
