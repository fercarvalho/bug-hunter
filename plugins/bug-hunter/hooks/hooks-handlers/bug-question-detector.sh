#!/bin/bash
# Detecta quando o usuário pergunta sobre completude de bugs
# e injeta instrução de re-verificação exaustiva

input=$(cat)
prompt=$(echo "$input" | jq -r '.prompt // empty' 2>/dev/null | tr '[:upper:]' '[:lower:]')

# Padrões de perguntas sobre bugs em pt-BR e en
bug_patterns=(
  "mais algum bug"
  "algum outro bug"
  "tem mais bug"
  "certeza"
  "procure de novo"
  "mais algum"
  "algum outro"
  "any more bug"
  "any other bug"
  "are you sure"
  "look again"
  "double check"
  "mais erros"
  "algum erro"
  "temos mais"
  "ainda tem"
)

detected=false
for pattern in "${bug_patterns[@]}"; do
  if echo "$prompt" | grep -qi "$pattern"; then
    detected=true
    break
  fi
done

if [ "$detected" = true ]; then
  # Injeta instrução de re-verificação forçada
  injection="⚠️ INSTRUÇÃO OBRIGATÓRIA: O usuário está perguntando se existem mais bugs. Você DEVE:
1. Reler o(s) arquivo(s) relevante(s) COMPLETAMENTE do início ao fim (não confie na memória)
2. Lançar agentes paralelos especializados (lógica/dados, estado/tipos, UX/acessibilidade)
3. Só declarar 'não há mais bugs' após passar por TODAS as categorias de análise
NÃO responda baseado em análises anteriores. Faça uma verificação NOVA e EXAUSTIVA agora."

  echo "$input" | jq --arg msg "$injection" '.systemPrompt = ($msg + "\n\n" + (.systemPrompt // ""))'
else
  echo "$input"
fi
