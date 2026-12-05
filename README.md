# 🔐 Ataque de Força Bruta com Medusa e Kali Linux

Este é um projeto prático feito para o bootcamp de **Introdução à Cibersegurança** da [DIO](https://web.dio.me/). O objetivo foi simular, em um ambiente totalmente controlado, como funciona um ataque de força bruta contra senhas — e entender, na prática, por que esse tipo de ataque funciona e como se proteger dele.

> ⚠️ **Aviso:** todos os testes foram feitos em um laboratório isolado (rede *host-only* no VirtualBox), usando máquinas criadas de propósito para prática de segurança (Metasploitable 2 e DVWA). Nunca tente esse tipo de ataque em sistemas que não sejam seus ou sem autorização — isso é crime.

## 🧪 O que foi feito

Usei duas máquinas virtuais no VirtualBox, ligadas por uma rede interna (host-only), sem acesso à internet:

- **Kali Linux** → a máquina "atacante", com as ferramentas de teste (Nmap, Medusa).
- **Metasploitable 2** → a máquina "alvo", de propósito vulnerável, rodando serviços como FTP e um ambiente web (DVWA).

A partir daí, segui 4 passos:

1. Escanear o alvo com **Nmap** para ver quais portas e serviços estavam abertos.
2. Criar listas simples de usuários e senhas.
3. Usar o **Medusa** para tentar descobrir a senha do serviço **FTP**.
4. Usar o **Medusa** novamente, agora contra o formulário de login do **DVWA** (uma aplicação web vulnerável), para testar força bruta em um serviço web.

## 1️⃣ Escaneamento com Nmap e primeiro contato com o FTP

![Nmap scan e conexão FTP](images/01-nmap-scan-e-conexao-ftp.jpg)

Usei o Nmap para escanear as portas abertas da máquina Metasploitable 2:

```bash
nmap -sV -p 21,22,80,445,139 192.168.56.101
```

O resultado mostrou vários serviços abertos, entre eles o **FTP (porta 21)**. Em seguida, tentei me conectar manualmente a esse serviço FTP, e a conexão foi aceita com sucesso — porém, ainda sem usuário e senha, então não tinha acesso de fato. Isso confirmou que o serviço estava ativo e era um bom alvo para o próximo passo: o ataque de força bruta.

## 2️⃣ Criando as wordlists e atacando o FTP com Medusa

![Ataque de força bruta no FTP com Medusa](images/02-medusa-ataque-ftp.jpg)

Criei duas listas simples, direto no terminal, com o comando `echo`: uma de possíveis usuários ([`wordlists/users.txt`](wordlists/users.txt)) e outra de possíveis senhas ([`wordlists/pass.txt`](wordlists/pass.txt)).

Depois usei o **Medusa** para testar todas as combinações possíveis entre essas duas listas contra o serviço FTP:

```bash
medusa -h 192.168.56.101 -U users.txt -P pass.txt -M ftp -t 6
```

O que cada opção faz:

- `-h` → endereço IP do alvo
- `-U` → arquivo com a lista de usuários
- `-P` → arquivo com a lista de senhas
- `-M` → qual serviço será atacado (nesse caso, `ftp`)
- `-t` → quantidade de tentativas em paralelo (threads), para o teste ser mais rápido

O Medusa foi testando usuário por usuário, senha por senha, até encontrar uma combinação válida:

```
ACCOUNT FOUND: [ftp] Host: 192.168.56.101 User: msfadmin Password: msfadmin [SUCCESS]
```

Ou seja: o usuário **msfadmin** com a senha **msfadmin** — uma senha bem fraca, igual ao nome do usuário.

## 3️⃣ Confirmando o acesso ao FTP

![Acesso ao FTP confirmado](images/03-acesso-ftp-confirmado.jpg)

Para ter certeza de que a credencial encontrada realmente funcionava, me conectei de novo ao FTP, agora digitando o usuário e a senha descobertos:

```bash
ftp 192.168.56.101
```

E o servidor respondeu com `230 Login successful`, confirmando que o acesso foi obtido com sucesso através do ataque de força bruta.

## 4️⃣ Força bruta em um formulário web (DVWA)

![Ataque de força bruta no DVWA com Medusa](images/04-medusa-ataque-dvwa.jpg)

O DVWA (*Damn Vulnerable Web Application*) é uma aplicação web feita de propósito com falhas de segurança, para treino. Ela tem uma página de login comum, com campos de usuário e senha.

Usei o Medusa de novo, mas dessa vez contra o módulo **HTTP**, usando as mesmas listas de usuários e senhas:

```bash
medusa -h 192.168.56.101 -U users.txt -P pass.txt -M http -m PAGE:'/dvwa/login.php' -m FORM:'username=USER&password=PASS&Login=Login' -m 'FAIL=Login failed'
```

O que cada parte faz:

- `-M http` → indica que o alvo agora é uma aplicação web (e não mais o FTP)
- `-m PAGE` → o caminho da página de login no servidor
- `-m FORM` → o corpo da requisição enviada no login, com os nomes dos campos do formulário (`username`, `password`, `Login`)
- `-m FAIL` → o texto que aparece na página quando o login falha (`Login failed`); é assim que o Medusa sabe diferenciar uma tentativa que deu certo de uma que falhou

**Observação importante:** nesse teste, o Medusa retornou `ACCOUNT FOUND` para quase todas as combinações testadas. Isso é um sinal de que o texto configurado em `FAIL` pode não ter batido exatamente com a resposta real do DVWA, gerando *falsos positivos* (o Medusa "achando" que deu certo quando não deu). Isso virou um aprendizado importante: **todo resultado de uma ferramenta automatizada precisa ser validado manualmente**, tentando o login de verdade na tela do DVWA antes de confiar no resultado.

## 📚 O que eu aprendi com esse projeto

- Senhas fracas (iguais ao nome do usuário, ou muito simples) são descobertas muito rápido por ferramentas automatizadas.
- Um ataque de força bruta só precisa de duas coisas: uma lista de usuários e uma lista de senhas — não precisa ser nada sofisticado para funcionar contra um alvo mal configurado.
- O mesmo tipo de ataque pode ser usado contra serviços bem diferentes (FTP, formulário web), só muda o "módulo" usado na ferramenta.
- Resultado de ferramenta automatizada não é verdade absoluta: é preciso confirmar manualmente antes de considerar um achado como válido.

## 🛡️ Como se proteger desse tipo de ataque

- Nunca usar senhas fracas ou óbvias (como `123456`, `password`, ou a senha igual ao usuário).
- Ativar **bloqueio de conta** após algumas tentativas de login erradas.
- Usar **autenticação em duas etapas (2FA/MFA)** sempre que possível.
- Evitar deixar serviços como FTP expostos sem necessidade; preferir alternativas mais seguras (como SFTP).
- Monitorar e registrar tentativas de login falhas, para perceber um ataque em andamento.

## 📁 Estrutura do repositório

```
dio-medusa-bruteforce/
├── README.md
├── images/              # Capturas de tela de cada etapa
└── wordlists/
    ├── users.txt        # Lista de usuários usada nos testes
    └── pass.txt         # Lista de senhas usada nos testes
```

## 🔗 Referências

- [Kali Linux – Site Oficial](https://www.kali.org/)
- [DVWA – Damn Vulnerable Web Application](http://www.dvwa.co.uk/)
- [Medusa – Documentação](http://www.foofus.net/jmk/medusa/medusa.html)
- [Nmap – Manual Oficial](https://nmap.org/book/)

---

Projeto feito durante o bootcamp de Introdução à Cibersegurança da [DIO](https://web.dio.me/).
