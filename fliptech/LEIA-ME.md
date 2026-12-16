# FlipTech Desk

Acesso remoto da FlipTech Soluções, feito a partir do [RustDesk](https://github.com/rustdesk/rustdesk) (licença AGPL-3.0).
Este repositório é uma cópia modificada. O código-fonte continua aberto, como a licença pede.

## O que muda em relação ao RustDesk

- Nome: **FlipTech Desk** (internamente `FlipTechDesk`, sem espaço, porque o Windows usa esse nome no serviço e na pasta de instalação).
- Ícone e logo da FlipTech (`res/`, `flutter/assets/`, `flutter/windows/runner/resources/`).
- Cor de destaque vermelha da marca, `#ED3237` (`flutter/lib/common.dart`).
- Textos do executável no Windows (`flutter/windows/runner/Runner.rc`, `Cargo.toml`, `libs/portable/Cargo.toml`).
- Servidor próprio embutido no build, quando os segredos abaixo existem (`fliptech/aplicar-marca.sh`).
- Os builds automáticos do projeto original (noturno e semanal) não rodam nesta cópia.

Os avisos de copyright do RustDesk (Purslane Tech Pte. Ltd.) foram mantidos.

## Como gerar o instalador (grátis)

1. Em **Actions**, libere os workflows desta cópia.
2. Opcional: em **Settings > Secrets and variables > Actions**, crie `FLIPTECH_SERVER` (IP ou domínio do seu servidor) e `FLIPTECH_KEY` (conteúdo de `id_ed25519.pub`). Sem eles, o teste usa o servidor público do RustDesk.
3. O workflow **FlipTech Desk (Windows)** roda a cada push no ramo `fliptech-marca`, ou pelo botão *Run workflow*.
4. Ao terminar (cerca de 1 hora), o arquivo `fliptech-desk-<versão>-x86_64.exe` fica em **Artifacts**, na página da execução.

O executável sai sem assinatura de código, então o Windows mostra um aviso do SmartScreen na primeira vez.

## App Android (APK de teste)

- Nome "FlipTech Desk", ícone FlipTech e identificador próprio `br.com.fliptech.desk`, para instalar ao lado do RustDesk original (`flutter/android/app`).
- O workflow **FlipTech Desk (Android)** gera `fliptech-desk-<versão>-aarch64.apk` (celulares atuais) e `-armv7.apk` (celulares antigos) em **Artifacts**.
- O APK é assinado com a chave de teste criada em cada build. Para instalar uma versão nova, desinstale a anterior antes. Uma chave fixa fica para a versão final.
