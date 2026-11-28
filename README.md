# SuperStats

Página para o Monitor do Sistema do KDE Plasma 6.

- Ponteiros analógicos para CPU, memória e GPU, com faixa vermelha a partir de 85 %
- Carga, frequência e temperatura por núcleo
- Composição da memória, swap e temperatura dos pentes (quando há sensor)
- Histórico de uso da GPU, VRAM, temperatura, potência e clocks
- Rede por interface, com gráfico de download e upload
- Armazenamento por volume, com ocupação, leitura e escrita

Interface em português, espanhol ou inglês, conforme o idioma do sistema. Segue o tema claro ou escuro.

As traduções ficam em `package/contents/ui/lang/`, dentro do pacote: o KDE não
carrega catálogos gettext de um estilo instalado pela loja.

![SuperStats (dados fictícios)](screenshots/demo-1600x1100.png)

## Instalar

```sh
./install.sh      # sem sudo
./uninstall.sh    # para remover
```

## Sobre a carga por pente de memória

O Linux não mede uso por módulo de RAM: o controlador intercala os dados entre os
pentes. Por isso a página mostra a composição da memória como um todo e, por
pente, apenas a temperatura, se o módulo e o driver (`spd5118` ou `jc42`) a
fornecerem. A numeração segue a ordem dos sensores, não a dos slots da placa.

## Desempenho

Medido só no contêiner, com renderização por software (sem aceleração gráfica),
em 1600×1100:

| Cenário | Uso de um núcleo |
|---|---|
| SuperStats | cerca de 123 % |
| SuperStats com animações desligadas no KDE | cerca de 15 % |
| Página oficial "Visão geral" | 6 a 8 % |

A diferença vem das animações, que redesenham a janela. Com GPU o custo deve
cair bastante, mas isso **ainda não foi medido**.

## Testes

```sh
git config core.hooksPath dev/hooks   # verificação de segredos antes de cada commit
tests/run.sh --quick                  # estáticos, componentes QML e instalação
tests/run.sh                          # inclui carregamento da página e memória (~8 min)
```

Requer Docker e [gitleaks](https://github.com/gitleaks/gitleaks).

## Publicar na loja (store.kde.org / Pling)

Rode `./build-store.sh`. São dois envios, nesta ordem:

| Arquivo em `dist/` | Categoria |
|---|---|
| `superstats-face-X.Y.Z.tar.gz` | Plasma 6 Charts Faces |
| `SuperStats.page` | System Monitor Pages |

As categorias são as que o próprio Monitor do Sistema consulta
(`/usr/share/knsrcfiles/`). A página depende do estilo: diga isso na descrição
dela, com o link do estilo (instalável em "Obter novos estilos de exibição").

Antes de publicar:

- [ ] Testar em um Plasma 6 real, com discos e interfaces de rede
- [ ] Medir o uso de CPU com GPU real (ver "Desempenho")
- [ ] Confirmar o autor e o ID `io.github.diolinux.superstats` em `package/metadata.json`
- [ ] Confirmar a licença (GPL-3.0-or-later)
- [ ] Tirar capturas no seu computador. As `demo-*.png` usam dados **fictícios**

## Desenvolvimento

Requer Docker. O ambiente fica isolado do sistema.

```sh
docker build -t superstats-dev dev/
dev/run.sh env WAIT=25 bash /w/dev/screenshot.sh dark 1600x1100 screenshots/dark.png
dev/run.sh bash /w/dev/sizes.sh      # capturas em vários tamanhos
dev/run.sh bash /w/dev/cpu.sh        # uso de CPU comparado à página oficial
```

`DEMO=1` troca os sensores reais por uma máquina fictícia (32 threads, três
discos, duas interfaces). Ao editar o código, evite que o tamanho de um texto
dependa de um layout que depende do texto: o laço trava a página sem erro no log.
