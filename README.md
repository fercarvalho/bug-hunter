# bug-hunter

Plugin para o [Claude Code](https://claude.ai/code) que executa caça exaustiva de bugs com metodologia multi-agente, rastreamento obrigatório via TodoWrite e aprovação em plan mode antes de qualquer correção.

---

## O problema que resolve

Sem uma metodologia estruturada, o Claude tende a encontrar bugs de forma incremental (1–3 por rodada) e declarar "está limpo" prematuramente. Depois de um "você tem certeza?", aparecem mais bugs. Depois de outro, mais ainda.

Este plugin torna esse padrão impossível:

- Leitura do arquivo completo antes de qualquer análise
- 3 agentes independentes em paralelo eliminam viés de confirmação
- TodoWrite como portão: 0 itens pendentes é pré-requisito para declarar vitória
- Verificação de regressões captura bugs introduzidos pelas próprias correções

---

## Instalação

```bash
# 1. Clone o repositório em qualquer pasta local
git clone https://github.com/fercarvalho/bug-hunter.git ~/bug-hunter-plugin

# 2. Registre como marketplace local no Claude Code
claude plugins marketplace add ~/bug-hunter-plugin

# 3. Instale o plugin
claude plugins install bug-hunter@bug-hunter-plugin

# 4. Reinicie o Claude Code
```

---

## Uso

### Comando manual

```
/bug-hunt src/components/MeuComponente.tsx
```

Inicia o workflow completo de 6 fases: leitura → análise paralela → lista consolidada → aprovação → correção total → verificação de regressões.

### Hook automático

Sempre que você perguntar algo como:

> "mais algum bug?", "certeza?", "procure de novo", "are you sure?", "double check"

O hook intercepta a mensagem e injeta uma instrução obrigando o Claude a reler o arquivo do zero e rodar os agentes paralelos novamente — em vez de responder por memória.

---

## Fluxo de execução

```
/bug-hunt arquivo.tsx
        ↓
   Fase 1: Ler arquivo completo (sem delegar)
        ↓
   ┌─────────────────────────────────────┐
   │  Fase 2: 3 Agentes em PARALELO      │
   │  A: Lógica + Dados + Async          │
   │  B: Estado + Tipos + Dead code      │
   │  C: UX + A11y + Exportações         │
   └─────────────────────────────────────┘
        ↓
   Fase 3: TodoWrite — lista consolidada
   (nenhuma correção feita ainda)
        ↓
   Fase 4: EnterPlanMode → aprovação do usuário
        ↓
   Fase 5: Corrigir TODOS de uma vez
        ↓
   Fase 6: Reler arquivo → checar regressões
        ↓
   TodoWrite: 0 itens pendentes → concluído
```

```
Usuário: "mais algum bug?"
        ↓
   Hook detecta o padrão
        ↓
   Injeta: instrução de re-verificação obrigatória
        ↓
   Claude relê o arquivo + roda agentes paralelos
   (não responde por memória)
```

---

## O que o plugin analisa

| Agente | Categorias |
|--------|-----------|
| **A — Lógica e Dados** | Cálculos incorretos, NaN/Infinity, divisão por zero, race conditions, error handling, stale closures |
| **B — Estado e Tipos** | Dependências de hooks, memory leaks, dead code, TypeScript inconsistente, funções sem memoização |
| **C — UX e Acessibilidade** | Empty states, dark mode, valores enganosos, exportações (PDF/CSV), aria-*, loading states |

O arquivo `skills/bug-hunt/references/categories.md` detalha padrões específicos por linguagem (React/TypeScript, Python, JavaScript).

---

## Limitações

Este plugin melhora significativamente a cobertura de bugs, mas **não garante completude**. Cada passagem é probabilística — o hook de "certeza?" existe exatamente porque passagens adicionais sempre podem encontrar mais coisas.

Para máxima confiabilidade, combine com:

- Testes automatizados (unit + integração)
- ESLint com `eslint-plugin-react-hooks`
- TypeScript em modo `strict`

---

## Estrutura de arquivos

```
bug-hunter/
├── .claude-plugin/
│   └── plugin.json
├── README.md
├── skills/
│   └── bug-hunt/
│       ├── SKILL.md
│       ├── README.md
│       └── references/
│           └── categories.md
└── hooks/
    ├── hooks.json
    └── hooks-handlers/
        └── bug-question-detector.sh
```

---

## Autor

Fernando Carvalho — [contato@fercarvalho.com](mailto:contato@fercarvalho.com)
