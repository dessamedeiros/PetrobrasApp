# Rumo à Petrobras 2027

Aplicativo para iPhone que organiza os estudos para o concurso da Petrobras (Analista de Sistemas, Engenharia de Software). Funciona sem internet e guarda tudo no próprio aparelho.

<p>
  <img src="docs/hoje.png" width="240" alt="Tela Hoje, com contagem regressiva e os assuntos do dia">
  <img src="docs/cronograma.png" width="240" alt="Cronograma com os assuntos distribuídos por dia">
  <img src="docs/fotos.png" width="240" alt="Aba Fotos, para registrar os estudos do dia">
</p>

## Funcionalidades

- **Cronograma automático:** distribui mais de 400 assuntos entre os dias de estudo, conforme a data da prova, o peso de cada matéria e os dias disponíveis. Pendências podem ser redistribuídas.
- **Revisão espaçada:** agenda revisões 1, 7 e 30 dias após a conclusão de um assunto.
- **Flashcards e caderno de erros**, com repetição programada.
- **Registro de horas e pomodoro**, com gráficos de constância e de desempenho.
- **Álbum de fotos dos estudos**, com data, legenda e várias matérias por foto.
- **Cópia de segurança** do progresso em texto.

## Tecnologias

- **Swift, SwiftUI e WebKit:** estrutura do app, armazenamento em arquivos e integração com câmera, fototeca e compartilhamento.
- **HTML, CSS e JavaScript puro:** interface e regras do planner, sem bibliotecas externas.

## Como funciona

| Arquivo | Papel |
| --- | --- |
| `PetrobrasApp/index.html` | Interface e regras: cronograma, revisões, gráficos |
| `PetrobrasApp/ContentView.swift` | Exibe a interface em uma `WKWebView` e salva o progresso em arquivo |
| `PetrobrasApp/Fotos.swift` | Guarda as fotos em arquivos e as entrega à interface |

A interface conversa com o código nativo por mensagens (`WKScriptMessageHandlerWithReply`). As imagens são servidas por um esquema de URL próprio (`WKURLSchemeHandler`), o que evita guardar fotos no `localStorage`, que tem espaço limitado.

## Como executar

Requer Xcode 16 ou mais novo e iOS 16 ou mais novo. Abra `PetrobrasApp.xcodeproj`, escolha um simulador e clique em ▶. Para instalar em um iPhone, veja o [LEIA-ME](LEIA-ME.md).

## Sobre

Projeto pessoal de estudos, desenvolvido com apoio de IA (Claude Code). Não tem vínculo com a Petrobras.
