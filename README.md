<div align="center">

<img src="assets/logo.png" alt="ARA 307" width="180"/>

# ARA 307

### Um agente com uma função específica: **análise numérica e estatística em Ada**

[![Ada](https://img.shields.io/badge/Ada-2012-2f7bff?style=flat-square&logo=ada&logoColor=white)](https://ada-lang.io)
[![GNAT](https://img.shields.io/badge/GNAT-13-2dd4bf?style=flat-square)](https://gcc.gnu.org/wiki/GNAT)
[![Versão](https://img.shields.io/badge/versão-0.1.0-fbbf24?style=flat-square)](CHANGELOG.md)
[![Licença](https://img.shields.io/badge/licença-MIT-green?style=flat-square)](LICENSE)

Média, regressão, raízes, integrais e probabilidade — em **português**, com **passo a passo** e **LaTeX**.
Nada de dependências externas: só o compilador **GNAT** e a biblioteca padrão de Ada.

<img src="assets/banner.png" alt="ARA 307 — análise numérica e estatística em Ada" width="100%"/>

</div>

---

## 🎬 Demonstração

<div align="center">

<img src="assets/demo.gif" alt="Demonstração do ARA 307" width="90%"/>

</div>

---

## ✨ O que ele faz

| Área | Operações |
|---|---|
| **Estatística descritiva** | média, mediana, moda, quartis, amplitude, variância e desvio padrão (populacional e amostral) |
| **Regressão** | reta de mínimos quadrados `y = a·x + b`, com R² |
| **Raízes** | bisseção e método de Newton para polinômios |
| **Cálculo numérico** | integral pela regra de Simpson e derivada por diferenças centrais |
| **Contagem** | fatorial, combinação e permutação |
| **Probabilidade** | CDF da normal padrão e PMF binomial |

Tudo com **tipagem forte e checagem de intervalos em tempo de compilação** — do jeito Ada de ser: se compila, tem boas chances de estar certo.

## 🚀 Instalação

### Pré-requisitos

- **GNAT 13+** (vem com o GCC no Ubuntu/Debian)
- `make`

```bash
# Ubuntu / Debian
sudo apt install gnat
```

### Compilar

```bash
git clone https://github.com/allyxzs/ara307.git
cd ara307
make
```

O executável fica em `bin/ara307`.

## 💻 Como usar

### Pergunta única

```bash
./bin/ara307 "media de 2, 4, 6, 8"
```

```text
ARA 307 · Média
  Entrada  : n = 4
  Resultado: 5
  Passo a passo:
    1. Somo os valores e divido pela quantidade (n = 4).
  LaTeX    : \bar{x} = 5
```

### Modo conversa

```bash
./bin/ara307
```

```text
ARA 307 › desvio padrao de 2, 4, 4, 4, 5, 5, 7, 9
ARA 307 · Desvio padrão
  Resultado: 2
  ...
ARA 307 › sair
```

### Interface web local

```bash
./bin/ara307 --serve
# abra http://127.0.0.1:3070
```

A página aceita o pedido em linguagem natural e responde via `POST /api/solve` em JSON:

```bash
curl -X POST http://127.0.0.1:3070/api/solve \
  -H 'Content-Type: application/json' \
  -d '{"prompt": "raiz de x^2 - 4 entre 0 e 3"}'
```

```json
{"operation": "Raiz (bisseção)", "result": "2", "latex": "x \\approx 2", "steps": ["..."]}
```

## 📸 Prints

### Interface web

![Interface web do ARA 307](assets/screenshot-web.png)

### Terminal

![ARA 307 no terminal](assets/screenshot-cli.png)

### Estatística visualizada

![Histograma e curva normal](assets/screenshot-stats.png)

## 🧮 Exemplos

```bash
./bin/ara307 "media de 2, 4, 6, 8"                    # → 5
./bin/ara307 "desvio padrao de 2, 4, 4, 4, 5, 5, 7, 9" # → 2
./bin/ara307 "regressao de [1, 2, 3] e [2, 3, 4]"      # → y = 1·x + 1  (R² = 1)
./bin/ara307 "raiz de x^2 - 4 entre 0 e 3"             # → 2
./bin/ara307 "integral de x^2 de 0 a 1"                # → 0.3333333333
./bin/ara307 "derivada de x^2 em 3"                    # → 6
./bin/ara307 "fatorial de 5"                           # → 120
./bin/ara307 "combinacao de 10 e 3"                    # → 120
./bin/ara307 "probabilidade normal de 1.96"            # → 0.975002
```

Ou rode todos de uma vez:

```bash
sh examples/exemplos.sh
```

## 🧪 Testes

```bash
make test
```

Os testes cobrem os motores de estatística e análise numérica e o agente de ponta a ponta, com pedidos em português.

## 📁 Estrutura

```text
ara307/
├── src/
│   ├── ara307.ads            # pacote raiz e tipos comuns
│   ├── ara307-stats.ads/adb  # média, mediana, desvio, regressão...
│   ├── ara307-numerics.ads/adb # polinômios, bisseção, Newton, Simpson...
│   ├── ara307-agent.ads/adb  # interpreta os pedidos em português
│   ├── ara307-cli.ads/adb    # terminal: pergunta única e modo conversa
│   ├── ara307-web.ads/adb    # servidor HTTP local (GNAT.Sockets)
│   └── ara307_main.adb       # ponto de entrada
├── tests/
│   └── test_ara307.adb       # testes (harness próprio, sem dependências)
├── examples/
│   └── exemplos.sh           # exemplos de uso no terminal
├── tools/
│   └── generate_assets.py    # gera logo, banner, prints e GIF
├── assets/                   # logo, banner, prints e GIF
├── Makefile
├── CHANGELOG.md
└── LICENSE
```

## 🧠 Por que Ada?

- **Tipos fortes e intervalos com checagem:** um índice fora do intervalo ou um `k > n` na combinação vira erro de compilação ou exceção clara, não resultado silenciosamente errado.
- **Sem dependências:** tudo usa a biblioteca padrão — o projeto inteiro compila com um único `make`.
- **Concorrência e contratos** (pré/pós-condições) são parte da linguagem, o que deixa o motor numérico mais fácil de auditar.

## 🔒 Segurança e limites

- A interface web escuta **apenas em `127.0.0.1`** — nada é exposto na rede.
- Fatorial, combinação e permutação usam inteiros de 64 bits (`Long_Long_Integer`); valores muito grandes estouram e o agente avisa em vez de devolver um número errado.
- A derivada numérica usa diferenças centrais com `h = 1e-6`; a integral usa Simpson com 1000 intervalos.

## 📜 Licença

MIT — veja [LICENSE](LICENSE).

---

<div align="center">

**ARA 307** · análise numérica e estatística em Ada · projeto de **allyxzs**

</div>
