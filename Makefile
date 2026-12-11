.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: Network Flow Research Suite
# ----------------------------------------------------------------

PYTHON   = python3

REPEATS ?= 2
TIMEOUT ?= 16
WORKERS ?= 1

.PHONY: actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel hooks ci help all \
        bench-all bench-pipeline bench-latex bench-publish bench-research sync-all check-all \
        latex build-latex release-map reports book report ic monolith proposal poster \
        editorial cards minibooks notebooks slides \
        apps impl exp generate dimacs \
        bench bench-ic bench-book bench-smoke bench-tables bench-plots bench-artifacts \
        format clang-format prettier format-cpp format-md test setup clean clear distclean clean-results sync-code

all: help

ACTIONS_REPOS = .
UI            = sh .scripts/ui.sh

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	. ./.scripts/ui.sh; \
	printf "\n  Network Flow — Suíte de Pesquisa & Implementações em Grafos\n"; \
	_ui_help_sec "Pipelines de Benchmark & Publicação:"; \
	_ui_help_cmd "bench-publish"    "Benchmark (80 instâncias) + gera artefatos + compila relatórios (PDFs)"; \
	_ui_help_cmd "bench-research"   "Pipeline total do zero: DIMACS + benchmark + compila toda a suíte LaTeX"; \
	_ui_help_cmd "bench-all"        "Benchmark completo + sincronização de tabelas/gráficos (sem compilar PDFs)"; \
	_ui_help_cmd "sync-all"         "Sincroniza algoritmos C++, gera artefatos e reconstrói o monólito"; \
	_ui_help_cmd "check-all"        "Valida headers C++23, compilação de drivers, testes e integridade de sync"; \
	_ui_help_sec "Compilação de Relatórios & Livro:"; \
	_ui_help_cmd "reports"          "Compila os relatórios institucionais (ic.pdf, report.pdf, monolith.pdf, poster.pdf)"; \
	_ui_help_cmd "latex"            "Compila todos os documentos da suíte LaTeX (6 PDFs)"; \
	_ui_help_cmd "book"             "Compila exclusivamente a monografia do livro (book.pdf)"; \
	_ui_help_cmd "report"           "Compila o relatório formal institucional UFABC (report.pdf)"; \
	_ui_help_cmd "ic"               "Compila o texto da IC com leitura limpa (ic.pdf)"; \
	_ui_help_cmd "monolith"         "Gera e compila o monólito autocontido para Overleaf (monolith.pdf)"; \
	_ui_help_cmd "proposal"         "Compila a proposta do projeto de pesquisa (proposal.pdf)"; \
	_ui_help_cmd "poster"           "Compila o pôster do Simpósio de IC da UFABC (poster.pdf)"; \
	_ui_help_sec "Artefatos Editoriais Vivos (Pós-IC):"; \
	_ui_help_cmd "editorial"        "Compila todas as famílias editoriais (cards, minibooks, notebooks, slides)"; \
	_ui_help_cmd "cards"            "Compila os cards de referência rápida (latex/cards)"; \
	_ui_help_cmd "minibooks"        "Compila os mini-books monotemáticos (latex/minibooks)"; \
	_ui_help_cmd "notebooks"        "Compila os cadernos ICPC e Maratona (latex/notebooks)"; \
	_ui_help_cmd "slides"           "Compila as apresentações Beamer (latex/slides)"; \
	_ui_help_sec "Módulos Individuais & Experimentos:"; \
	_ui_help_cmd "dimacs"           "Gera todas as 80 instâncias de referência DIMACS + suíte bipartida"; \
	_ui_help_cmd "bench"            "Executa todos os benchmarks (IC e Livro/Pós-IC)"; \
	_ui_help_cmd "bench-ic"         "Executa e gera exclusivamente os benchmarks da IC (latex/tables, latex/figures)"; \
	_ui_help_cmd "bench-book"       "Executa e gera os benchmarks do Livro / Pós-IC (latex/book/tables, latex/book/figures)"; \
	_ui_help_cmd "bench-smoke"      "Smoke-test rápido: 1 instância .max e 1 .min (para depuração rápida)"; \
	_ui_help_cmd "bench-artifacts"  "Gera tabelas finais (compactas, exaustivas) e gráficos para LaTeX"; \
	_ui_help_sec "Módulos de Código & Experimentos:"; \
	_ui_help_cmd "impl"             "Valida a sintaxe C++23 de todos os headers de algoritmos"; \
	_ui_help_cmd "apps"             "Compila e executa as aplicações reais (Segmentação de Imagens)"; \
	_ui_help_cmd "exp"              "Compila os drivers executáveis de benchmark (maxflow/mincost)"; \
	_ui_help_cmd "generate"         "Gera instâncias sintéticas adicionais (grade, esparsas, piores casos)"; \
	_ui_help_cmd "dimacs"           "Baixa geradores oficiais e cria instâncias canônicas DIMACS"; \
	_ui_help_sec "Qualidade, Formatação & Git:"; \
	_ui_help_cmd "test"             "Executa a suíte de testes de algoritmos e aplicações"; \
	_ui_help_cmd "format"           "Formata todos os códigos C++ (clang-format) e documentação (prettier)"; \
	_ui_help_cmd "clang-format"     "Formata exclusivamente códigos C++ (.hpp/.cpp) com clang-format"; \
	_ui_help_cmd "prettier"         "Formata exclusivamente arquivos Markdown (.md) com prettier"; \
	_ui_help_cmd "sync-code"        "Sincroniza algoritmos das Implementações com o LaTeX e monólito"; \
	_ui_help_cmd "setup"            "Configura os githooks locais e permissões canônicas"; \
	_ui_help_sec "Limpeza:"; \
	_ui_help_cmd "clean"            "Limpa artefatos de compilação em todos os submódulos"; \
	_ui_help_cmd "distclean"        "Expurga tudo incluindo instâncias DIMACS geradas"; \
	_ui_help_cmd "clean-results"    "Remove resultados de medições, tabelas e gráficos gerados"; \
	_ui_help_sec "Parâmetros de Benchmark (Customizáveis via CLI):"; \
	printf "    %-22s %s\n" "WORKERS=1" "Trabalhadores concorrentes (padrão: 1, rigor científico)"; \
	printf "    %-22s %s\n" "REPEATS=2" "Repetições por algoritmo em cada instância (padrão: 2)"; \
	printf "    %-22s %s\n" "TIMEOUT=16" "Tempo limite em segundos por algoritmo (padrão: 16s)"; \
	_ui_help_sec "CI/CD & GitHub Actions:"; \
	_ui_help_cmd "actions"          "Resumo enxuto dos últimos runs de CI/CD (via gh)"; \
	_ui_help_cmd "actions-audit"    "Auditoria estruturada de CI/CD (jobs, falhas e sinais)"; \
	_ui_help_cmd "actions-logs"     "Exibe logs de falha dos últimos runs (via gh)"; \
	_ui_help_cmd "actions-logs-all" "Exibe log completo de todos os últimos runs (via gh)"; \
	_ui_help_cmd "actions-rerun"    "Re-executa apenas jobs falhos/cancelados"; \
	_ui_help_cmd "actions-cancel"   "Cancela todos os runs ativos/travados"; \
	printf '\n'

### ================================
### BATCH & WORKFLOW COMMANDS
### ================================
bench-all: dimacs exp bench-pipeline

bench-pipeline: dimacs exp
	printf "\n==> [1/5] Executando benchmarks nas instâncias de referência...\n"
	(cd "experiments" && $(MAKE) WORKERS=$(WORKERS) REPEATS=$(REPEATS) TIMEOUT=$(TIMEOUT) run)
	printf "\n==> [2/5] Gerando tabelas brutas de experimentos...\n"
	(cd "experiments" && $(MAKE) tables)
	printf "\n==> [3/5] Gerando gráficos de desempenho...\n"
	(cd "experiments" && $(MAKE) plots)
	printf "\n==> [4/5] Sincronizando CSVs e gerando artefatos finais consolidados para o LaTeX...\n"
	(cd "experiments" && $(MAKE) sync-csv)
	$(PYTHON) .scripts/generate_bench_artifacts.py
	printf "\n==> [5/5] Reconstruindo monólito LaTeX integrado...\n"
	$(PYTHON) .scripts/build_monolith.py
	printf "\n==> Pipeline de benchmarks concluído com sucesso total!\n\n"

bench-publish: dimacs exp bench-all reports
	printf "\n==> Pipeline de benchmarks e publicação de relatórios concluído com sucesso!\n\n"

bench-research: dimacs exp bench-all latex
	printf "\n==> Pipeline de reprodução científica completa (DIMACS + Benchmarks + Suíte LaTeX) concluído com sucesso!\n\n"

bench-latex: dimacs exp bench-pipeline latex
	printf "\n==> Pipeline de benchmarks e compilação LaTeX concluídos com sucesso!\n\n"

sync-all: sync-code bench-artifacts
	$(PYTHON) .scripts/build_monolith.py
	printf "%s\n" "Todos os códigos, artefatos de benchmark e monólito sincronizados!"

check-all: impl exp test
	printf "%s\n" "Verificando integridade da sincronização de apêndices e monólito..."
	$(PYTHON) .scripts/sync_listings.py --check
	$(PYTHON) .scripts/build_monolith.py --check
	printf "\n==> Todas as verificações de integridade e qualidade passaram com sucesso!\n\n"

### ================================
### FORMATTING & PRETTIER
### ================================
format: format-cpp format-md
	printf "%s\n" "Formatação completa (C++ e Markdown) concluída com sucesso!"

clang-format: format-cpp
prettier: format-md

format-cpp:
	printf "%s\n" "Formatando todos os códigos C++ (.hpp, .cpp, .h, .c) com clang-format..."
	find . -type f \( -name "*.hpp" -o -name "*.cpp" -o -name "*.h" -o -name "*.c" \) -not -path "*/.*/*" -exec clang-format -i {} +

format-md:
	if command -v prettier > "/dev/null" 2>&1; then \
		printf "%s\n" "Formatando documentação e configurações com prettier..."; \
		prettier --write "**/*.{md,json,jsonc,yml,yaml,html,css}" --ignore-path .gitignore > "/dev/null" 2>&1 || true; \
	elif command -v npx > "/dev/null" 2>&1; then \
		printf "%s\n" "Formatando documentação e configurações com prettier..."; \
		npx --yes prettier --write "**/*.{md,json,jsonc,yml,yaml,html,css}" --ignore-path .gitignore > "/dev/null" 2>&1 || true; \
	else \
		printf "%s\n" "Aviso: prettier não encontrado no sistema. Formatação ignorada."; \
	fi

### ================================
### REPO CONFIGURATION & HOOKS
### ================================
setup:
	git config core.hooksPath .githooks
	chmod 0755 .githooks/*

### ================================
### LATEX SUITE
### ================================
latex:
	(cd "latex" && $(MAKE) all)

build-latex: sync-code latex
	mkdir -p dist
	cp latex/*.pdf dist/

release-map:
	printf "latex/book.tex\tbook.pdf\n"
	printf "latex/ic.tex\tic.pdf\n"
	printf "latex/monolith.tex\tmonolith.pdf\n"
	printf "latex/poster.tex\tposter.pdf\n"
	printf "latex/proposal.tex\tproposal.pdf\n"
	printf "latex/report.tex\treport.pdf\n"

reports:
	(cd "latex" && $(MAKE) reports)

book:
	(cd "latex" && $(MAKE) book)

report:
	(cd "latex" && $(MAKE) report)

ic:
	(cd "latex" && $(MAKE) ic)

monolith:
	(cd "latex" && $(MAKE) monolith)

proposal:
	(cd "latex" && $(MAKE) proposal)

poster:
	(cd "latex" && $(MAKE) poster)

editorial:
	(cd "latex" && $(MAKE) editorial)

cards:
	(cd "latex" && $(MAKE) cards)

minibooks:
	(cd "latex" && $(MAKE) minibooks)

notebooks:
	(cd "latex" && $(MAKE) notebooks)

slides:
	(cd "latex" && $(MAKE) slides)

sync-code:
	$(PYTHON) .scripts/sync_listings.py
	$(PYTHON) .scripts/build_monolith.py

### ================================
### IMPLEMENTATIONS & BENCHMARKS
### ================================
apps:
	(cd "applications" && $(MAKE) build)

impl:
	(cd "implementations" && $(MAKE) check)

exp:
	(cd "experiments" && $(MAKE) drivers)

generate:
	(cd "experiments" && $(MAKE) generate)

dimacs:
	(cd "experiments" && $(MAKE) dimacs)

bench: exp
	(cd "experiments" && $(MAKE) WORKERS=$(WORKERS) REPEATS=$(REPEATS) TIMEOUT=$(TIMEOUT) run)

bench-ic: exp
	(cd "experiments" && $(MAKE) WORKERS=$(WORKERS) REPEATS=$(REPEATS) TIMEOUT=$(TIMEOUT) ic)

bench-book: exp
	(cd "experiments" && $(MAKE) WORKERS=$(WORKERS) REPEATS=$(REPEATS) TIMEOUT=$(TIMEOUT) book)

bench-smoke: exp
	(cd "experiments" && $(MAKE) bench-smoke)

bench-tables:
	(cd "experiments" && $(MAKE) tables)

bench-plots:
	(cd "experiments" && $(MAKE) plots)

bench-artifacts:
	(cd "experiments" && $(MAKE) sync-csv)
	$(PYTHON) .scripts/generate_bench_artifacts.py

test:
	(cd "implementations" && $(MAKE) test)
	(cd "applications" && $(MAKE) test)

### ================================
### CLEANING
### ================================
clean:
	(cd "latex" && $(MAKE) distclean)
	(cd "applications" && $(MAKE) clean)
	(cd "implementations" && $(MAKE) clean)
	(cd "experiments" && $(MAKE) clean)
	rm -rf .venv bin/ build/ dist/ .tmp/ *.log
	find . -type d -name "__pycache__" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".ruff_cache" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type d -name ".mypy_cache" -exec rm -rf {} + 2> "/dev/null" || true

clear: clean

distclean: clean
	(cd "experiments" && $(MAKE) distclean)

clean-results:
	(cd "experiments" && $(MAKE) clean-results)

hooks:
	$(UI) step "Configurando ganchos Git (.githooks)..."
	chmod 0755 .githooks/pre-commit .githooks/commit-msg 2> "/dev/null" || true
	git config core.hooksPath .githooks 2> "/dev/null" || true
	$(UI) ok "core.hooksPath -> .githooks"

ci: test
	$(UI) ok "Pipeline local CI concluído"

### ================================
### GITHUB ACTIONS CLI
### ================================
actions:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py summary $(ACTIONS_REPOS)

actions-audit:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py audit $(ACTIONS_REPOS)

actions-logs:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-failed $(ACTIONS_REPOS)

actions-logs-all:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-all $(ACTIONS_REPOS)

actions-rerun:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py rerun $(ACTIONS_REPOS)

actions-cancel:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py cancel $(ACTIONS_REPOS)
