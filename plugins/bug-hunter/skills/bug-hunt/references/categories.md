# Categorias de Bugs por Linguagem/Framework

## React + TypeScript (detectado por imports React, hooks, .tsx)

### Lógica e Dados
- Cálculos com || 0 mascarando valores legítimos zero
- Number() sem isFinite() para dados de API
- Variação percentual com Math.abs() onde sinal importa
- Datas com problemas de timezone (new Date("YYYY-MM-DD") = UTC)

### React/Hooks
- useEffect sem dep array adequado
- useCallback/useMemo ausentes para funções usadas como deps
- Funções puras definidas dentro do componente (deveriam ser externas)
- setState após unmount (sem AbortController ou isMounted check)
- finally em async sem checar se ainda montado

### UX/Renderização
- Empty state que não cobre tipos inválidos de dados
- Código morto em condições sempre falsas (ex: array.length === 0 quando sempre >= 3)
- Barra de progresso com width negativo quando valor < 0
- Texto e barra com lógicas de cálculo diferentes (inconsistência visual)

### Exportações
- CSV com separador de dados mas sem escapar aspas duplas
- CSV adicionando seções desnecessárias quando não há dados comparativos
- revokeObjectURL síncrono após click (quebra Safari)
- PDF com fórmula de paginação errada

### Acessibilidade
- aria-hidden ausente em ícones decorativos
- Múltiplos h1 ou hierarquia de headings incorreta
- Tabelas sem scope="col" nos th
- Tabelas sem aria-label ou caption

## Python
- Mutabilidade de argumentos default (def f(x=[]))
- Exceções silenciadas com bare except
- Recursos não fechados (sem context manager)
- Comparações com None usando == em vez de is

## JavaScript Genérico
- == em vez de === para comparações
- Promises não tratadas (sem .catch ou try/catch)
- Event listeners sem removeEventListener
- var em vez de const/let (hoisting inesperado)
