# Skill: bug-hunt

Skill que implementa o workflow de caça exaustiva de bugs do plugin `bug-hunter`.

---

## Invocação

```
/bug-hunt <caminho-do-arquivo>
```

**Exemplos:**
```
/bug-hunt src/components/Dashboard.tsx
/bug-hunt src/utils/dateUtils.ts
/bug-hunt app/api/transactions/route.ts
```

Também é ativada automaticamente quando você usa linguagem natural como:
> "caça bugs em Dashboard.tsx", "encontre todos os bugs", "análise completa de bugs"

---

## As 6 fases

### Fase 1 — Leitura Completa
O Claude lê o arquivo inteiro antes de qualquer análise. Sem leitura parcial, sem usar o que está na memória de sessões anteriores. Para arquivos grandes, lê em blocos consecutivos garantindo cobertura total.

### Fase 2 — Análise Paralela (3 agentes simultâneos)
Três agentes especializados são lançados **em paralelo** — uma única mensagem com 3 chamadas de ferramenta. Cada agente recebe o conteúdo completo do arquivo e tem foco exclusivo:

**Agente A — Lógica, Dados e Assíncrono**
- Cálculos incorretos e operações matemáticas com edge cases
- Valores nulos, undefined, NaN, Infinity não tratados
- Divisão por zero, arrays vazios, strings vazias
- Race conditions, falta de cleanup em efeitos
- Error handling incompleto ou incorreto
- Sequência incorreta de operações assíncronas
- Stale closures e captura de variáveis desatualizadas

**Agente B — Estado, Ciclo de Vida e Tipos**
- Dependências faltando ou erradas em hooks (useMemo, useCallback, useEffect)
- Memory leaks (setState após unmount, event listeners não removidos)
- Código morto ou inacessível (dead code, condições sempre falsas)
- Tipos TypeScript inconsistentes ou casts sem validação
- Variáveis não utilizadas, imports desnecessários
- Funções redefinidas a cada render sem memoização

**Agente C — UX, Renderização, Exportações e Acessibilidade**
- Empty states que não cobrem todos os casos
- Cores, dark mode, classes CSS inconsistentes ou conflitantes
- Textos ou valores enganosos para o usuário
- Exportações (PDF, CSV, JSON) com dados incorretos, encoding errado, colunas extras/faltando
- Elementos aria-* ausentes, headings fora de hierarquia, ícones decorativos sem aria-hidden
- Loading states ausentes em operações longas
- Botões/links sem feedback visual de estado

### Fase 3 — Consolidação no TodoWrite
Após receber os relatórios dos 3 agentes:
1. Duplicatas removidas (mesmo bug reportado por múltiplos agentes)
2. Cada bug classificado como 🔴 Crítico | 🟡 Médio | 🟢 Baixo
3. Todos adicionados ao TodoWrite no formato `[🔴/🟡/🟢] Linha X: descrição`
4. **Nenhuma correção feita ainda**

### Fase 4 — Plano de Correção (EnterPlanMode)
O Claude entra em plan mode e apresenta ao usuário:
- Total de bugs por severidade
- Lista completa organizada por categoria
- Ordem de correção proposta (críticos primeiro)

**Nenhuma edição acontece sem aprovação explícita.**

### Fase 5 — Correção Total
Após aprovação, todos os bugs da lista são corrigidos de uma vez. Cada item do TodoWrite é marcado como concluído conforme as correções acontecem.

### Fase 6 — Verificação de Regressões
O arquivo inteiro é relido após todas as correções. O Claude verifica:
- As correções introduziram novos bugs?
- Algum bug da lista ficou incompleto?
- Houve inconsistências criadas pelas próprias correções?

Se qualquer problema novo for encontrado, o fluxo reinicia a partir da Fase 3. Só declara "concluído" após passar esta verificação com TodoWrite zerado.

---

## Regras que a skill nunca viola

- Não declara "não há bugs" sem completar as 6 fases
- Não corrige bugs incrementalmente (um de cada vez entre prompts)
- Não pula a Fase 6 de verificação de regressões
- Sempre usa agentes paralelos na Fase 2 (nunca sequencial)
- TodoWrite deve ter 0 itens pendentes antes de declarar vitória

---

## Arquivos desta skill

| Arquivo | Conteúdo |
|---------|----------|
| `SKILL.md` | Definição da skill com frontmatter e instruções para o Claude |
| `README.md` | Este arquivo — documentação para humanos |
| `references/categories.md` | Padrões de bugs específicos por linguagem/framework |
