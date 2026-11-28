# SuperStats

Página para o Monitor do Sistema do KDE Plasma 6, com um visual mais completo e
informativo.

![SuperStats (dados fictícios)](screenshots/demo-1600x1100.png)

*Captura feita com dados fictícios.*

## O que mostra

- Ponteiros analógicos para CPU, memória e GPU, com faixa vermelha a partir de 85 %
- Carga por núcleo, com frequência e temperatura quando há espaço e sensor
- Composição da memória, swap e temperatura dos pentes (quando há sensor)
- Histórico de uso da GPU, VRAM, temperatura, potência e clocks
- Rede por interface, com gráfico de download e upload
- Armazenamento por volume, com ocupação, leitura e escrita

Usa somente os sensores do próprio KDE: não instala serviços nem executa scripts
para coletar dados. Segue o tema claro ou escuro, com interface em português,
espanhol ou inglês, conforme o idioma do sistema.

## Instalar

Requer o Plasma 6, com o Monitor do Sistema e o módulo QtQuick Shapes.

```sh
./install.sh      # sem sudo
./uninstall.sh    # para remover
```

Depois, feche e abra o Monitor do Sistema e escolha a página **SuperStats**.

## Sobre a carga por pente de memória

O Linux não mede uso por módulo de RAM: o controlador intercala os dados entre os
pentes. Por isso a página mostra a composição da memória como um todo e, por
pente, apenas a temperatura, se o módulo e o driver (`spd5118` ou `jc42`) a
fornecerem. A numeração segue a ordem dos sensores, não a dos slots da placa.

## Testes

Requer Docker e [gitleaks](https://github.com/gitleaks/gitleaks).

```sh
tests/run.sh --quick   # estáticos, componentes QML, instalação e segredos
tests/run.sh           # inclui carregamento da página e memória (cerca de 8 min)
```

## Desenvolvimento

O ambiente roda em Docker, isolado do sistema.

```sh
git config core.hooksPath dev/hooks   # verifica segredos antes de cada commit
docker build -t superstats-dev dev/
dev/run.sh bash /w/dev/sizes.sh       # capturas em vários tamanhos
dev/run.sh bash /w/dev/cpu.sh         # CPU e memória, para comparar versões
```

As capturas usam uma máquina fictícia (32 threads, três discos e duas
interfaces). A do tema claro usa os sensores reais e fica em
`screenshots/local/`, fora do git.

| Pasta | Conteúdo |
|---|---|
| `package/` | estilo de sensor (QML); traduções em `contents/ui/lang/` |
| `page/` | a página do Monitor do Sistema |
| `branding/` | logo (SVG e PNG), gerado por `gerar-logo.py` |
| `dev/` | ambiente de desenvolvimento e simulador de sensores |
| `tests/` | testes automatizados |
| `docs/` | [decisões técnicas](docs/decisoes.md) |

Ao editar o código, evite que o tamanho de um texto dependa de um layout que
depende do texto: o laço trava a página sem erro no log.

## Licença

[GPL-3.0-or-later](LICENSE)
