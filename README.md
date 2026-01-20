# Aris Mac Cleaner 🧹

Sistema de manutenção automática para macOS.

**Criado por Salvador Reis**

## Instalação rápida

```bash
npx aris-mac-cleaner
```

Ou instalar globalmente:

```bash
npm install -g aris-mac-cleaner
aris-mac-cleaner
```

## O que faz?

- ✅ Limpa caches (Chrome, Spotify, npm, Xcode, etc.)
- ✅ Remove ficheiros temporários
- ✅ Liberta espaço em disco
- ✅ Mostra diagnóstico do sistema
- ✅ Calcula Health Score (0-100)

## Screenshot

```
╔══════════════════════════════════════════════════════════════════╗
║                    ARIS MAC CLEANER v2.0                         ║
╚══════════════════════════════════════════════════════════════════╝

▶ FASE 1: DIAGNÓSTICO DO SISTEMA
  • Disco      92Gi livres    ✓ Excelente
  • RAM        60% em uso     ✓ OK
  • Swap       615MB          ✓ OK
  • CPU        42%            ✓ OK

▶ FASE 2: ANÁLISE DE LIMPEZA
  • Google Cache               142 MB
  • npm Cache                 1522 MB
  → Total a libertar: ~2 GB

▶ FASE 3: LIMPEZA EM PROGRESSO
  ✓ npm cache
  ✓ Google Cache
  ✓ Logs do sistema

╔══════════════════════════════════════════════════════════════════╗
║                         RELATÓRIO FINAL                          ║
║   Disco: 94Gi disponíveis                                        ║
║   Libertado: +2 GB                                               ║
║   Health Score: 100/100 - Excelente                              ║
╚══════════════════════════════════════════════════════════════════╝

✓ Pronto para trabalhar!
```

## Requisitos

- macOS (Darwin)
- Node.js >= 14

## Licença

MIT © Salvador Reis
