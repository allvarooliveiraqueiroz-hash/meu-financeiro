# MAPA

Site de uma página só (HTML + JS puro, sem build). Publicado pelo GitHub Pages a partir da `main`.
Banco: Supabase (login + tabela `mf_user_data`, um JSON por conta).

## Arquivos

| Arquivo | O que faz |
|---|---|
| `index.html` | O app inteiro: visual (CSS), telas, contas e regras |
| `sw.js` | Guarda o app no aparelho pra abrir sem internet |
| `manifest.webmanifest` | Nome, cor e ícone do app instalado |
| `icon-192.png`, `icon-512.png`, `apple-touch-icon.png` | Ícones |
| `.nojekyll` | Faz o GitHub Pages servir os arquivos como estão |
| `supabase/*.sql` | Tabelas e funções do banco (cópia do que já está aplicado) |
| `README.md` | Apresentação e link do site |

## Quer mudar X → mexa em Y

Tudo abaixo fica no `index.html`. Procure o nome com Ctrl+F.

| Quer mudar | Mexa em |
|---|---|
| Cores, tamanhos, modo escuro | `<style>` no topo (escuro = `html.escuro ...`) |
| Uma tela/aba | `telaInicio`, `telaLancamentos`, `telaFixos`, `telaCartao`, `telaVale`, `telaPoupanca`, `telaPlanejado`, `telaMetas`, `telaPerfil` |
| Menu de abas | `var ABAS` |
| Botões (o que cada um faz) | `var ACOES` |
| Formulários (salvar) | `document.addEventListener('submit'` |
| Campos novos nos dados | `dadosPadrao` e `normalizarDados` |
| Contas do mês (entrou, saiu, saldo, Pix) | `totaisDoPeriodo` |
| Vale-alimentação (acumulativo) | `resumoVale` |
| Fatura, parcelas, pagamento | `cartaoDoMes`, `statusFatura`, `abrirPagarFatura` |
| Ciclo da fatura (dia 15 ao 14) | `mesFaturaDaCompra` (em que fatura a compra cai) |
| Vencimento e aviso da fatura | `vencimentoDaFatura`, `periodoFatura`, `avisosVencimento` |
| Avisos do topo do Início | `avisosInicio` |
| Alertas inteligentes | `gerarInsights` |
| Gráfico mês a mês | `cardEvolucao` |
| Metas (simulador, marcos) | `blocoProjecaoMeta`, `registrarAporte` |
| Fixos automáticos | `gerarFixosDoMes` |
| Login, criar conta, senha | `authEntrar`, `authCriar`, `trocarSenha`, `recuperarSenha` |
| Salvar/carregar da nuvem, offline | `salvarNuvem`, `carregarDadosDoUsuario`, `persistir` |
| Endereço/chave do banco | `var SB_URL` |
| Dados da demo | `dadosDemo` |
| Planilha e backup | `exportarPlanilha`, `exportarBackup`, `lerArquivoBackup` |
| Tabelas/funções do banco | `supabase/*.sql` (e aplicar no Supabase) |

## Ao publicar uma mudança
1. Edite e envie para a `main` → o site atualiza em 1–2 min.
2. Mudou o `index.html`? Troque `var CACHE` no `sw.js` (ex.: `mf-v9-2b` → `mf-v9-2c`).
3. Atualize a versão em `VERSAO` (comentário no topo do `index.html`).

## Não mexer
- Site antigo (surge.sh) e o banco dele.
- No Supabase, tabelas que não começam com `mf_` são de outros projetos.
