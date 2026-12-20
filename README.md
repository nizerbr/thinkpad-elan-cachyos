# ELAN 04f3:0c4b no Arch Linux e CachyOS

Receita para instalar pelo pacman o módulo ELAN distribuído pela Lenovo para Ubuntu 22.04. Testei no ThinkPad E14 Gen 4 com CachyOS e KDE Plasma. O driver padrão detectava o leitor, mas falhava com erro de protocolo durante o cadastro.

O projeto contém uma receita de empacotamento e um diagnóstico em Bash. O makepkg baixa o arquivo diretamente da Lenovo, confere o SHA-256 do ZIP e do módulo extraído e preserva o binário original. A biblioteca libfprint-tod carrega esse módulo e o fprintd gerencia o cadastro.

## Antes de instalar

Execute como usuário comum, em uma sessão local.

```bash
git clone https://github.com/nizerbr/thinkpad-elan-cachyos.git
cd thinkpad-elan-cachyos
bash diagnostico.sh
```

Se aparecer **ELAN 04f3:0c4b detectado**, confira os pacotes ausentes. O diagnóstico retorna 1 quando há componentes pendentes, 2 se o sensor estiver ausente e 3 se faltar pacman. Ele não lê digitais.

Se o leitor já funciona, mantenha o driver atual. A troca de biblioteca afeta todos os leitores do sistema. Tenha sua senha disponível. Se já houver digitais de outro driver, talvez seja preciso cadastrá-las de novo.

## Instalação

Use um sistema x86_64 atualizado com base-devel, git e yay. Leia o [PKGBUILD do libfprint-tod](https://aur.archlinux.org/packages/libfprint-tod) e o [PKGBUILD deste projeto](PKGBUILD) antes de compilar. O AUR é mantido pela comunidade.

```bash
yay -S --needed libfprint-tod
sudo pacman -S --needed fprintd
pacman -T 'libcrypto.so=3-64'
```

A substituição esperada é de libfprint por libfprint-tod. Se o gerenciador pedir para remover fprintd ou outros componentes inesperados, cancele. Se o último comando listar uma dependência ausente, instale o pacote que fornece libcrypto.so.3 na sua distribuição. No CachyOS testado, ele se chama openssl-3.

Na pasta do projeto, execute os comandos abaixo. Se a validação falhar, interrompa a instalação e confira a versão na página da Lenovo.

```bash
makepkg -si && sudo systemctl restart fprintd.service
bash diagnostico.sh
fprintd-list "$USER"
```

O nome esperado é **ELAN Fingerprint Sensor**. Se aparecer **ElanTech Fingerprint Sensor**, o driver genérico ainda pode estar ativo. Confira as mensagens com `journalctl -b -u fprintd -n 20`.

## Cadastrar e testar

Para cadastrar ou substituir o indicador direito, execute sem sudo.

```bash
fprintd-enroll -f right-index-finger
fprintd-verify -f right-index-finger
```

Apoie o dedo no centro do botão de ligar sem pressioná-lo. Entre as leituras, levante o dedo e varie ligeiramente o ângulo. Aguarde **enroll-completed** e depois **verify-match**.

No KDE Plasma, procure **Usuários** nas Configurações do Sistema e selecione **Configurar autenticação por impressão digital**. Teste a tela de bloqueio com Meta+L. Este pacote não muda o PAM, o sudo nem o login inicial. O uso da digital nesses serviços depende da configuração da distribuição.

## Resultado e limites

| Componente | Ambiente testado |
| --- | --- |
| Notebook | ThinkPad E14 Gen 4, ELAN 04f3:0c4b |
| Sistema | CachyOS x86_64, Plasma 6.8.4 |
| Serviço | fprintd 1.94.5 |
| Biblioteca | libfprint-tod 1.95.2+tod1-2 |
| Módulo | Lenovo 0.0.8, libcrypto.so.3 |

O cadastro passou por 13 etapas. A primeira verificação falhou. Após recadastrar o indicador, o teste retornou verify-match. Houve uma falha intermitente de inicialização na tela de bloqueio. Ainda falta validar no Arch puro, em outros modelos e após suspensão prolongada.

## Voltar ao driver padrão

Se você instalou os dois pacotes deste guia e não depende de outro módulo TOD, confira a transação proposta antes de confirmar.

```bash
sudo pacman -R thinkpad-elan-0c4b-tod
sudo pacman -S libfprint
sudo systemctl restart fprintd.service
```

## Créditos

- [Lenovo DS560939](https://support.lenovo.com/br/pt/downloads/ds560939) fornece o módulo proprietário e os termos de uso. Os binários ficam fora do repositório.
- [libfprint-tod](https://gitlab.freedesktop.org/3v1n0/libfprint/-/tree/tod) fornece o suporte aos módulos de terceiros.
- [Relatos anteriores sobre o ELAN 04f3:0c4b](https://github.com/omacom/omarchy/issues/7483) descrevem o erro com o driver genérico e a alternativa TOD.
- [ArchWiki sobre fprint](https://wiki.archlinux.org/title/Fprint) detalha a integração com o sistema.

Para relatar um problema, informe o modelo, o ID USB, as versões dos pacotes e a mensagem de erro. Não envie arquivos de /var/lib/fprint, senhas ou números de série.
