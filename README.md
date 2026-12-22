# shared-ai-memory

**[English](#english) | [Português](#português)**

---

## English

> [!NOTE]
> **This project was created 100% by Claude Code**, Anthropic's AI coding tool. All the code, rules and documentation were written by the AI, based on the author's idea and requests.

One personal memory, in plain text files, shared by all your AIs.

You tell something once, and Muse, ChatGPT, Claude, Codex or any AI that can open the folder already knows it. No database, no server and no subscription of its own: just a folder in your Google Drive.

> [!IMPORTANT]
> **Recommended setup: Google Drive + Muse.**
>
> - **Keep the folder in Google Drive and connect every AI to it.** This is what makes it work anywhere. You can talk to ChatGPT on your phone, and what matters is saved for all the others.
> - **Use [Muse](https://ai.meta.com/muse/), Meta's AI agent, as the main AI.** It has a free plan, so you do not need to pay for Claude. The free plan has a usage limit, and Muse is not available in every country yet.

### How it works

```text
 ChatGPT, Claude, others             Main AI (Muse)
          |                               |
   create new notes                organizes them
          v                               v
       inbox/  ------------------>  main notes + diary

            all in the same Google Drive folder
```

- **`MAP.md`** is the entry point. It holds your settings, the rules and a list of all notes. Each AI reads it first and then only the notes it needs.
- **Only the main AI changes the main notes.** The others read everything and drop new notes in `inbox`. This avoids two AIs overwriting each other.
- **The main AI organizes the inbox.** It asks you first when something contradicts what is already there, looks like a guess, is too personal or needs deleting.
- **Diary.** The main AI records what was done, decided and left pending.
- **Changes can be undone.** Each one goes to `history.md`, and the original notes are kept.

### How it avoids saving useless things

The rules in `MAP.md` tell every AI to save only what will still be useful a month from now, one short note per conversation at most, and never one-off questions, guesses or suggestions you did not accept.

These are instructions, not a lock. AIs usually follow them, but take a look at what gets saved from time to time.

### Choose the main AI

| | Muse (recommended) | Claude Code |
|---|---|---|
| Cost | Free plan with a usage limit | Needs a paid Claude plan |
| Where it works | Phone and computer, through Google Drive | On your Windows computer |
| Inbox | At the start of a conversation about you, or when you ask | On its own, when you open the folder |
| Extras | None | `/diary` command and a check for unexpected changes |

Any other AI that can create, edit and move files in the folder can be the main one too. Just write its name in `MAP.md`.

### Step 1: put the folder in Google Drive

First, download the project: at the top of this page, click **Code**, then **Download ZIP**. Open your **Downloads** folder, right-click the ZIP and click **Extract All**, then **Extract**.

Now choose one of the two ways.

**A. With the installer (Windows, adds a daily backup)**

1. Install [Google Drive for desktop](https://www.google.com/drive/download/) and sign in.
2. Open the extracted folder and double-click **install.cmd**. If Windows shows a warning, click **More info**, then **Run anyway**.
3. Answer 4 questions, or press **Enter** to accept each suggestion: the main AI, the memory folder, the backup folder and the backup time.
4. Read the summary, type `y` and press **Enter**.

**B. Without installing anything (any computer, no daily backup)**

1. Open [drive.google.com](https://drive.google.com) and click **New**, then **Folder upload**.
2. Choose the `shared-ai-memory` folder that is **inside** the extracted folder.

### Step 2: connect the main AI

**Muse**

1. In Muse, open **Settings**, then **Connectors**.
2. Next to **Google Drive**, tap **Connect** and sign in with the account that holds the folder.
3. Send this message:

   ```text
   My personal memory is the "shared-ai-memory" folder in my Google Drive. You are its main AI. Remember these instructions for all our conversations:

   1. When the subject is me, my work, my projects or my decisions, read MAP.md in that folder first and follow its rules.
   2. At the start of those conversations, organize the new notes in "inbox", following "Organize the inbox" in MAP.md.
   3. Save to the diary when I make a decision, finish something important or leave something pending.
   4. If you can run recurring tasks, organize the inbox once a day and bring me the questions that need my answer.

   First, test your access: create the file "test.md" in "inbox", add a line to it and move it to "inbox/archived". Tell me which of the 3 steps worked. If they all worked, ask me up to 5 questions to start my memory, and show me the notes before saving them.
   ```

In our test in December 2026, Muse created, edited and moved files in Google Drive and organized the inbox following the rules. If creating works for you but editing or moving does not, allow those actions in the Google Drive connector settings, if your version shows them. If it still fails, choose another main AI and use Muse like the other AIs in step 3.

**Claude Code**

1. Run **install.cmd** and choose `2`.
2. Open the Claude app, click **Code**, then **Open folder** in the folder menu, and choose your memory folder.
3. Send: `Read MAP.md. Then ask me up to 5 questions to start my memory, and show me the notes before saving them.`

### Step 3: connect each of the other AIs

**Do this once for each AI you use.** Each one needs two things: access to your Google Drive and the text below.

```text
My personal memory is the "shared-ai-memory" folder in my Google Drive. When the subject is me, my work, my projects or my decisions, read MAP.md there first and follow its rules. You are not the main AI: you can read everything, but only create new files in the "inbox" folder, as plain .md files. Never edit, move or delete anything. When something in our conversation will still be useful a month from now, save it there and tell me in one line. If you cannot create the file, give me the text of the note.
```

| AI | Connect Google Drive | Where to paste the text |
|---|---|---|
| ChatGPT | Profile picture, **Settings**, **Apps** (or **Plugins**), **Google Drive**, **Connect** | **Settings**, **Personalization**, **Custom instructions** |
| Claude (chat) | **Settings**, **Connectors**, **Google Drive**, **Connect** | **Settings**, **Your Claude** (or **Account**), **Instructions for Claude** |
| Codex and other tools that open folders | Not needed. Open the memory folder on your computer | Not needed. They read `AGENTS.md` |
| Any other AI | In its settings, look for connectors, apps or integrations | In its custom instructions, or as a message asking it to remember |

These settings follow your account, so they usually work on your phone too. Menu names can change over time.

Some AIs can read Google Drive but not create files in it. In that case, save the text they give you as a `.md` file in `inbox`.

### Step 4: add your own rules

Your rules are at the top of `MAP.md`, under **My rules (edit here)**. There are two easy ways to change them:

- **Ask the main AI:** `Add this rule to "My rules" in MAP.md: always answer me in a short way.`
- **Edit the file yourself:** open `MAP.md` in Notepad, write one rule per line and save.

All the AIs read the same file, so a new rule works for all of them. You can also change the folders, for example adding one for your car, studies or travel.

### View the notes in Obsidian (optional)

In [Obsidian](https://obsidian.md), click the vault name in the bottom left corner, then **Manage vaults**. Next to **Open folder as vault**, click **Open** and choose the memory folder.

### What the installer changes

| Where | What |
|---|---|
| Memory folder | Creates the folders, the rules and 3 sample notes. In an existing memory, it only changes the "Main AI" line |
| Backup folder | Daily ZIP files and a `tools` folder with the scripts. Keeps the last 30, plus one per month |
| Task Scheduler | Adds the "Shared AI Memory Backup" task |
| `.shared-ai-memory.json` in your user folder | Remembers what was installed, so it can be removed |
| `.claude` folder, **only if you choose Claude Code** | Adds a marked block to `CLAUDE.md`, the `/diary` skill, and in `settings.json` 6 permissions and 1 hook that counts inbox notes |

It does not need administrator rights. Your existing Claude settings stay, and a safety copy is made before any change. To change the backup time, run **install.cmd** again.

### Remove it

Double-click **uninstall.cmd**. It removes the automation and keeps your notes and backups. Then disconnect Google Drive and delete the text from each AI.

### Privacy

- The project has no server and collects nothing. However, whatever an AI reads is sent to the company behind that AI, under its own terms.
- Check in each AI whether your conversations are used for training. In Muse, look in **Settings**, **Data controls**.
- Connecting Google Drive can give an AI access to other files in it. If that worries you, use a separate Google account just for the memory.
- The `sensitive` folder is only for organization. It is **not** encrypted or hidden: every AI with access to the folder can read it.
- Never store passwords, keys, or account or card numbers.
- **Never publish your own memory folder.** This repository only holds the empty template.

### Troubleshooting

| Problem | What to do |
|---|---|
| An AI cannot find the folder | Check that it is connected to the right Google account, and send it the folder link |
| An AI created a Google Doc instead of a `.md` file | Ask it to create a plain `.md` file. Google Docs do not go into the backup |
| "Memory folder unavailable" | Open Google Drive for desktop and wait for the folder to appear |
| The backup did not run | See `backup.log` in the backup folder. If the computer was off, it runs once the computer is back on |
| "This folder already has other files" | Choose a new or empty folder |
| The inbox was not organized | Tell the main AI: "organize the inbox" |

### License

[MIT](LICENSE). Use it, change it and share it.

---

## Português

> [!NOTE]
> **Este projeto foi criado 100% pelo Claude Code**, a ferramenta de programação com IA da Anthropic. Todo o código, as regras e a documentação foram escritos pela IA, a partir da ideia e dos pedidos do autor.

Uma memória pessoal só, em arquivos de texto simples, compartilhada por todas as suas IAs.

Você conta algo uma vez, e o Muse, o ChatGPT, o Claude, o Codex ou qualquer IA que consiga abrir a pasta já fica sabendo. Não tem banco de dados, servidor nem assinatura própria: é só uma pasta no seu Google Drive.

> [!IMPORTANT]
> **Configuração recomendada: Google Drive + Muse.**
>
> - **Deixe a pasta no Google Drive e conecte todas as suas IAs a ele.** É isso que faz funcionar em qualquer lugar. Você conversa com o ChatGPT no celular, e o que importa fica salvo para todas as outras.
> - **Use o [Muse](https://ai.meta.com/muse/), a IA agêntica da Meta, como IA principal.** Ele tem um plano gratuito, então você não precisa pagar o Claude. O plano gratuito tem um limite de uso, e o Muse ainda não está disponível em todos os países.

O projeto é todo em inglês, inclusive as pastas e as regras, mas **suas notas, regras e conversas podem ser em português**. Neste tutorial, os botões aparecem com o nome em inglês. Se o seu aplicativo estiver em português, procure o equivalente.

### Como funciona

```text
 ChatGPT, Claude e outras            IA principal (Muse)
          |                               |
    criam notas novas                 organiza
          v                               v
       inbox/  ------------------>  notas principais + diário

            tudo na mesma pasta do Google Drive
```

- **`MAP.md`** é a porta de entrada. Ele guarda suas configurações, as regras e a lista de todas as notas. Cada IA lê esse arquivo primeiro e depois só as notas de que precisa.
- **Só a IA principal altera as notas principais.** As outras leem tudo e deixam notas novas em `inbox`. Assim, uma IA não apaga o que a outra escreveu.
- **A IA principal organiza a `inbox`.** Ela pergunta antes quando algo contradiz o que já existe, parece suposição, é pessoal demais ou exige apagar.
- **Diário.** A IA principal anota o que foi feito, decidido e deixado pendente.
- **Dá para desfazer as mudanças.** Cada uma vai para `history.md`, e as notas originais são guardadas.

### Como ele evita guardar coisas inúteis

As regras do `MAP.md` mandam cada IA guardar só o que ainda será útil daqui a um mês, no máximo uma nota curta por conversa, e nunca perguntas soltas, suposições ou sugestões que você não aceitou.

São instruções, não uma trava. As IAs costumam seguir, mas vale olhar de vez em quando o que foi guardado.

### Escolha a IA principal

| | Muse (recomendado) | Claude Code |
|---|---|---|
| Custo | Plano gratuito com limite de uso | Exige um plano pago do Claude |
| Onde funciona | No celular e no computador, pelo Google Drive | No seu computador com Windows |
| `inbox` | No começo de uma conversa sobre você, ou quando você pedir | Sozinho, quando você abre a pasta |
| Extras | Nenhum | Comando `/diary` e aviso de mudanças inesperadas |

Qualquer outra IA que consiga criar, editar e mover arquivos na pasta também pode ser a principal. É só escrever o nome dela no `MAP.md`.

### Passo 1: coloque a pasta no Google Drive

Primeiro, baixe o projeto: no topo desta página, clique em **Code** e depois em **Download ZIP**. Abra a pasta **Downloads**, clique com o botão direito no ZIP e clique em **Extract All** e depois em **Extract**.

Agora escolha um dos dois jeitos.

**A. Com o instalador (Windows, com backup diário)**

1. Instale o [Google Drive for desktop](https://www.google.com/drive/download/) e entre na sua conta.
2. Abra a pasta extraída e dê dois cliques em **install.cmd**. Se o Windows mostrar um aviso, clique em **More info** e depois em **Run anyway**.
3. Responda a 4 perguntas, ou aperte **Enter** para aceitar cada sugestão:
   - "Which AI will be the main one": a IA principal (`1` para o Muse, `2` para o Claude Code);
   - "Where should your memory folder be?": onde fica a pasta da memória;
   - "Where should the daily backups go?": onde ficam os backups;
   - "At what time should the daily backup run?": a que horas o backup roda.
4. Leia o resumo, digite `y` (sim) e aperte **Enter**.

**B. Sem instalar nada (qualquer computador, sem backup diário)**

1. Abra [drive.google.com](https://drive.google.com) e clique em **New** e depois em **Folder upload**.
2. Escolha a pasta `shared-ai-memory` que está **dentro** da pasta extraída.

### Passo 2: conecte a IA principal

**Muse**

1. No Muse, abra **Settings** e depois **Connectors**.
2. Ao lado de **Google Drive**, toque em **Connect** e entre com a conta onde está a pasta.
3. Mande esta mensagem:

   ```text
   Minha memória pessoal é a pasta "shared-ai-memory" no meu Google Drive. Você é a IA principal dela. Lembre destas instruções em todas as nossas conversas:

   1. Quando o assunto for eu, meu trabalho, meus projetos ou minhas decisões, leia primeiro o MAP.md dessa pasta e siga as regras.
   2. No começo dessas conversas, organize as notas novas da "inbox", seguindo "Organize the inbox" no MAP.md.
   3. Grave no diário quando eu tomar uma decisão, terminar algo importante ou deixar algo pendente.
   4. Se você conseguir fazer tarefas recorrentes, organize a inbox uma vez por dia e me traga as perguntas que precisam da minha resposta.

   Primeiro, teste o seu acesso: crie o arquivo "test.md" em "inbox", acrescente uma linha nele e mova para "inbox/archived". Me diga quais dos 3 passos funcionaram. Se todos funcionaram, me faça até 5 perguntas para começar a minha memória e me mostre as notas antes de gravar. Escreva as notas em português.
   ```

No nosso teste, em dezembro de 2026, o Muse criou, editou e moveu arquivos no Google Drive e organizou a `inbox` seguindo as regras. Se ele criar o arquivo, mas não conseguir editar ou mover, libere essas ações nas configurações do conector do Google Drive, se a sua versão mostrar. Se ainda falhar, escolha outra IA principal e use o Muse como as outras IAs do passo 3.

**Claude Code**

1. Rode o **install.cmd** e escolha `2`.
2. Abra o aplicativo do Claude, clique em **Code**, depois em **Open folder** no menu de pastas, e escolha a sua pasta da memória.
3. Mande: `Leia o MAP.md. Depois me faça até 5 perguntas para começar a minha memória e me mostre as notas antes de gravar. Escreva as notas em português.`

### Passo 3: conecte cada uma das outras IAs

**Faça isto uma vez em cada IA que você usa.** Cada uma precisa de duas coisas: acesso ao seu Google Drive e o texto abaixo.

```text
Minha memória pessoal é a pasta "shared-ai-memory" no meu Google Drive. Quando o assunto for eu, meu trabalho, meus projetos ou minhas decisões, leia primeiro o MAP.md dela e siga as regras. Você não é a IA principal: pode ler tudo, mas só crie arquivos novos na pasta "inbox", em .md simples. Nunca altere, mova nem apague nada. Quando algo da nossa conversa ainda for útil daqui a um mês, guarde lá e me avise em uma linha. Se não conseguir criar o arquivo, me entregue o texto da nota.
```

| IA | Conectar o Google Drive | Onde colar o texto |
|---|---|---|
| ChatGPT | Foto de perfil, **Settings**, **Apps** (ou **Plugins**), **Google Drive**, **Connect** | **Settings**, **Personalization**, **Custom instructions** |
| Claude (chat) | **Settings**, **Connectors**, **Google Drive**, **Connect** | **Settings**, **Your Claude** (ou **Account**), **Instructions for Claude** |
| Codex e outras ferramentas que abrem pastas | Não precisa. Abra a pasta da memória no computador | Não precisa. Elas leem o `AGENTS.md` |
| Qualquer outra IA | Nas configurações, procure conectores, aplicativos ou integrações | Nas instruções personalizadas, ou em uma mensagem pedindo para ela lembrar |

Essas configurações ficam na sua conta, então costumam valer também no celular. Os nomes dos menus podem mudar com o tempo.

Algumas IAs leem o Google Drive, mas não criam arquivos nele. Nesse caso, salve o texto que elas entregarem como um arquivo `.md` em `inbox`.

### Passo 4: coloque as suas próprias regras

Suas regras ficam no começo do `MAP.md`, em **My rules (edit here)**. Há dois jeitos fáceis de mudar:

- **Peça à IA principal:** `Acrescente esta regra em "My rules" no MAP.md: sempre me responda de forma curta.`
- **Edite você mesmo:** abra o `MAP.md` no Notepad, escreva uma regra por linha e salve.

Todas as IAs leem o mesmo arquivo, então uma regra nova vale para todas. Você também pode mudar as pastas e criar, por exemplo, uma para carro, estudos ou viagens.

### Ver as notas no Obsidian (opcional)

No [Obsidian](https://obsidian.md), clique no nome do cofre no canto inferior esquerdo e depois em **Manage vaults**. Ao lado de **Open folder as vault**, clique em **Open** e escolha a pasta da memória.

### O que o instalador altera

| Onde | O quê |
|---|---|
| Pasta da memória | Cria as pastas, as regras e 3 notas de exemplo. Em uma memória que já existe, só muda a linha "Main AI" |
| Pasta de backup | Um ZIP por dia e uma pasta `tools` com os scripts. Guarda os últimos 30, mais um por mês |
| Task Scheduler | Cria a tarefa "Shared AI Memory Backup" |
| `.shared-ai-memory.json` na sua pasta de usuário | Lembra o que foi instalado, para poder remover |
| Pasta `.claude`, **só se você escolher o Claude Code** | Acrescenta um bloco marcado no `CLAUDE.md`, a skill `/diary` e, no `settings.json`, 6 permissões e 1 aviso que conta as notas da `inbox` |

Ele não precisa de permissão de administrador. Suas configurações atuais do Claude continuam lá, e uma cópia de segurança é feita antes de qualquer mudança. Para mudar o horário do backup, rode o **install.cmd** de novo.

### Remover

Dê dois cliques em **uninstall.cmd**. Ele remove a automação e mantém suas notas e seus backups. Depois, desconecte o Google Drive e apague o texto em cada IA.

### Privacidade

- O projeto não tem servidor e não coleta nada. Mas tudo o que uma IA lê é enviado para a empresa dona dela, conforme os termos dela.
- Veja em cada IA se as suas conversas são usadas para treinamento. No Muse, olhe em **Settings**, **Data controls**.
- Conectar o Google Drive pode dar à IA acesso a outros arquivos dele. Se isso preocupar você, use uma conta Google separada só para a memória.
- A pasta `sensitive` serve só para organizar. Ela **não** é criptografada nem escondida: toda IA com acesso à pasta consegue ler.
- Nunca guarde senhas, chaves, nem números de conta ou cartão.
- **Nunca publique a sua própria pasta de memória.** Este repositório só tem o modelo vazio.

### Problemas comuns

| Problema | O que fazer |
|---|---|
| Uma IA não acha a pasta | Veja se ela está conectada à conta Google certa e mande o link da pasta para ela |
| Uma IA criou um Google Doc em vez de um arquivo `.md` | Peça para criar um arquivo `.md` simples. Google Docs não entram no backup |
| "Memory folder unavailable" | Abra o Google Drive no computador e espere a pasta aparecer |
| O backup não rodou | Veja o `backup.log` na pasta de backup. Se o computador estava desligado, ele roda quando o computador voltar |
| "This folder already has other files" | Escolha uma pasta nova ou vazia |
| A `inbox` não foi organizada | Diga à IA principal: "organize the inbox" |

### Licença

[MIT](LICENSE). Use, mude e compartilhe.
