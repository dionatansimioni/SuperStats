# Decisões técnicas

## Fontes de dados (issue #3, 2026-11-28)

**Decisão:** o SuperStats usa somente os sensores do KDE (`ksystemstats`). Nada
é executado e nenhum arquivo do sistema é lido pelo estilo.

| Pedido | Situação com os sensores do KDE verificados (versão 6.6) |
|---|---|
| Nome da GPU | Disponível |
| Nome do processador | Não: `cpu/all/name` retorna "All" |
| Nome das memórias e modelo dos discos | Nenhum sensor encontrado; há o nome do volume (não verificado em hardware real) |
| NVENC, NVDEC, encoders | Nenhum sensor encontrado |
| NPU | Nenhum sensor encontrado (sem hardware com NPU para testar) |
| Interfaces Docker/Podman | Não verificado em um desktop real |
| Portas em escuta | Nenhum sensor encontrado |

Caminhos para os itens sem dado: contribuir os sensores ao `ksystemstats` (KDE),
ou rever esta decisão. Se as portas forem implementadas, a coleta será sem root.

## Tradução (issue #9, 2026-11-28)

**Decisão:** catálogos dentro do pacote (`contents/ui/lang/`), com inglês como
origem. Em teste no contêiner, o gettext do KDE encontrou o catálogo em
`~/.local/share/locale`, mas não dentro do pacote do estilo.
