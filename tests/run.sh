#!/bin/bash
# Roda toda a suíte. Uso: tests/run.sh [--quick]   (--quick pula fumaça e memória)
cd "$(dirname "$0")/.."
failed=0
step() {
    echo "== $1"; shift
    if out=$("$@" 2>&1); then echo "$out" | grep -E '^(memória|Totals|Ran )' ; echo "   ok"
    else echo "$out" | grep -v -i locale | tail -40; echo "   FALHOU"; failed=1; fi
}
command -v gitleaks >/dev/null || { echo "gitleaks é obrigatório" >&2; exit 1; }
step "segredos no histórico" gitleaks git --no-banner --redact .
step "segredos nos arquivos" gitleaks dir --no-banner --redact .
step "imagem de teste" docker build -q -t superstats-dev dev/
step "estáticos" timeout 300 dev/run.sh python3 -B -m unittest discover -s /w/tests -v
step "componentes QML" timeout 300 dev/run.sh env QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
    /usr/lib/qt6/bin/qmltestrunner -input /w/tests/qml
step "instalação" timeout 300 dev/run.sh bash /w/tests/install.sh
if [ "$1" != --quick ]; then
    for size in 1280x720 1600x1100 1920x1080; do
        step "página $size" timeout 200 dev/run.sh bash /w/tests/smoke.sh $size
    done
    step "memória" timeout 500 dev/run.sh bash /w/tests/smoke.sh 1600x1100 memory
fi
[ $failed = 0 ] && echo "TODOS OS TESTES PASSARAM" || echo "HÁ FALHAS"
exit $failed
