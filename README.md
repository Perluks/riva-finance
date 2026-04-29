# Riva Finance

App de gestão financeira pessoal com linguagem natural e IA. O usuário digita "gastei 50 reais no almoço" e o app registra, categoriza e exibe os gastos em um dashboard.

## Stack

| Camada | Tecnologia |
|---|---|
| Framework | Flutter 3 (Dart) |
| Backend | Supabase (Postgres + Auth + RLS) |
| State management | flutter_riverpod 2 |
| Charts | fl_chart 0.68 |
| Tipografia | Google Fonts (Playfair Display + DM Sans) |
| Formatação | intl (pt_BR) |
| IDs | uuid 4 |

## Como rodar localmente

```bash
# 1. Instalar dependências
flutter pub get

# 2. Rodar no dispositivo/emulador conectado
flutter run

# 3. Rodar na web
flutter run -d chrome
```

> **Pré-requisito:** Flutter SDK ≥ 3.0 instalado e configurado.

As credenciais do Supabase estão hardcoded em `lib/main.dart` (URL + anon key). Não há arquivo `.env` — considere mover para variáveis de ambiente em produção.

## Estrutura de pastas

```
lib/
├── core/
│   ├── theme.dart              # AppColors, AppTextStyles, AppTheme
│   └── supabase_client.dart    # Accessor global do SupabaseClient
│
├── features/
│   ├── chat/
│   │   ├── chat_screen.dart    # UI do chat (input bar, bolhas, empty state)
│   │   ├── chat_provider.dart  # StateNotifier: histórico + envio de mensagens
│   │   └── transaction_parser.dart  # Parser regex de linguagem natural → transação
│   │
│   └── dashboard/
│       ├── dashboard_screen.dart    # UI do dashboard (SliverAppBar, header, lista)
│       ├── dashboard_provider.dart  # FutureProvider: busca e agrega transações
│       └── widgets/
│           ├── spending_pie_chart.dart   # Gráfico de pizza interativo (fl_chart)
│           └── transactions_list.dart   # SliverList de tiles de transações
│
├── repositories/
│   ├── category_repository.dart    # getCategoryId(name) via Supabase
│   └── transaction_repository.dart # insert() via Supabase
│
└── main.dart  # Inicializa Supabase, faz signInAnonymously, monta o shell
```

## Banco de dados (Supabase)

Tabelas: `transactions`, `categories`, `chat_messages`, `profiles`

- RLS ativo em todas as tabelas
- Trigger que cria categorias padrão ao cadastrar um novo usuário

## Status atual das funcionalidades

| Funcionalidade | Status | Observação |
|---|---|---|
| Tema / design system | ✅ Completo | Cores, tipografia, Material3 |
| Shell / navegação | ✅ Completo | BottomNav com 2 abas |
| Chat UI | ✅ Completo | Bolhas, input, loading, error banner |
| Parser de linguagem natural | ✅ Completo | Regex + keywords por categoria |
| Dashboard UI | ✅ Completo | Header, gráfico, lista |
| Gráfico de pizza | ✅ Completo | Interativo, com legenda |
| Lista de transações | ✅ Completo | Tiles com ícone, categoria, valor |
| Autenticação anônima | ❌ Quebrado | Erro 500 no `signInAnonymously()` — trigger de profile |
| Leitura de dados reais | ❌ Bloqueado | Depende da auth funcionar |
| Escrita de dados reais | ❌ Bloqueado | Depende da auth funcionar |
| Integração com Claude AI | 🔲 Não iniciado | Parser local por enquanto |
| Botão de microfone | 🔲 Não iniciado | Placeholder desabilitado |
| Editar/excluir transação | 🔲 Não iniciado | — |
| Tela de categorias | 🔲 Não iniciado | — |
| Tela de perfil/configurações | 🔲 Não iniciado | — |
| Arquivo .env / secrets | ⚠️ Ausente | Keys hardcoded em main.dart |
