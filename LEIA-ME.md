# Petrobras 2027 — app para iPhone

App nativo para iOS (SwiftUI + WebKit) com todo o planner de estudos dentro dele.
Funciona sem internet e guarda o progresso no próprio iPhone.

## O que você precisa
- Um Mac com o **Xcode 16 ou mais novo** (grátis na App Store do Mac).
- Um **Apple ID** (o mesmo do iCloud serve).
- O iPhone com **iOS 16 ou mais novo** e um cabo USB.

## Passo a passo
1. Baixe o projeto e dê dois cliques em `PetrobrasApp.xcodeproj`.
2. No Xcode, clique em **PetrobrasApp** (o ícone azul no topo da lista à esquerda) → aba **Signing & Capabilities**.
   - Em **Team**, escolha seu Apple ID (se não aparecer: *Add an Account…*).
   - Se aparecer erro no **Bundle Identifier**, troque `com.estudos.petrobras2027` por algo só seu, por exemplo `com.seunome.petrobras2027`.
3. Conecte o iPhone no Mac e escolha-o no topo da janela, ao lado do botão ▶.
   - No iPhone: **Ajustes → Privacidade e Segurança → Modo de Desenvolvedor → ativar** (o iPhone reinicia).
4. Clique em **▶ (Run)**. Na primeira vez, o iPhone avisa que o desenvolvedor não é confiável:
   **Ajustes → Geral → VPN e Gerenciamento de Dispositivos → seu Apple ID → Confiar**.
5. Pronto: o app **Petrobras 2027** aparece na tela inicial, com o ícone de frutinhas.

Para testar sem iPhone, escolha um simulador (ex.: *iPhone 16*) no lugar do aparelho e clique em ▶.

## Bom saber
- **Apple ID grátis:** o app instalado vale por **7 dias**; depois é só conectar o iPhone e clicar em ▶ de novo.
  Seus dados **não se perdem** ao reinstalar. Com o Apple Developer Program (US$ 99/ano), vale por 1 ano e dá para usar o TestFlight.
- **Seus dados:** ficam salvos no iPhone, dentro do app. Para levar o progresso do artefato no Claude para o app:
  no artefato, **Ajustes → Cópia de segurança → Copiar tudo**; no app, cole no mesmo campo e toque em **Restaurar do texto**.
  Faça cópias de segurança de vez em quando (apagar o app apaga os dados).
- **Fotos:** a aba **Fotos** guarda as imagens dentro do app, só no iPhone. Elas não entram na cópia de segurança em texto
  e são apagadas se você apagar o app. Para guardar uma fora dele, abra a foto e toque em **Compartilhar → Salvar Imagem**.
- **Links** de videoaulas e PDFs abrem no Safari.
- O conteúdo do app está em `PetrobrasApp/index.html`. Para atualizar o app com uma versão nova, troque esse arquivo e clique em ▶.
