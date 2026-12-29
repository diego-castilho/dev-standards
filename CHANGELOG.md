# Changelog

All notable changes to this project will be documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Todas as mudanças notáveis deste projeto serão documentadas neste arquivo.
O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/),
e este projeto adere ao [Versionamento Semântico](https://semver.org/lang/pt-BR/).

---

## [Unreleased]

## [0.5.0] - 2026-12-29

### 🇧🇷 Português

#### Adicionado
- **Agente não entra mais como autor nem coautor.** A checagem `standards` recusa commit de autoria de agente, `Co-Authored-By` de Claude, Codex, Copilot e similares, rodapé "Generated with …" e link de sessão, nos commits e na descrição do PR. O rodapé que o Claude na nuvem acrescenta sozinho à descrição do PR só gera aviso. Coautoria de pessoas e commits de bots como o Dependabot continuam passando. O `install.sh` desliga a atribuição em `.claude/settings.json` e cria o `.codex/config.toml`. **Ao atualizar um projeto:** PR aberto com commit nesse formato precisa ter a mensagem refeita; o histórico já mergeado não muda.
- **Merge só com CI verde, garantido pelo GitHub.** O `rulesets.sh` passa a exigir, na `develop` e na `main`, os checks de `requiredChecks` (novo no `.standards.json`) aprovados e a branch atualizada, e fixa o método: merge commit na `develop`, squash na `main`. Antes de aplicar, confere se o PR mais recente tem todos os checks da lista, porque exigir um que não roda travaria todos os PRs.
- **O erro aparece antes do push.** Os hooks do git `commit-msg` e `pre-push`, em `.standards/hooks/`, aplicam as regras do CI na máquina: assunto, autoria, nome da branch, assinatura e documentos; push na `main` ou na `develop` é recusado. O instalador e o início de sessão do agente ligam os hooks em cada clone (à mão: `.standards/git-hooks.sh`), sem trocar hooks que o clone já use.
- **O agente não consegue mais contornar as proteções.** O `guard-bash.sh` recusa merge de PR com check vermelho ou rodando, `gh pr merge --admin`, `--no-verify` e merge ou commit pela API do GitHub, e pede confirmação para mudar rulesets, `core.hooksPath` ou `commit.gpgsign`. Commit local sem assinatura continua permitido; o `pre-push` impede que ele saia da máquina.

#### Alterado
- **O CI roda só no PR.** O `ci.yml` semeado perde o gatilho de push, que repetia o que o PR já tinha testado, e ganha um job `changes`: PR só de documentação e o merge de volta da `main` pulam o `verify`. **Ao atualizar um projeto:** o `ci.yml` é do projeto; leve a mudança para ele, preencha `requiredChecks` e só então rode o `rulesets.sh`.
- **A `develop` só muda por PR, inclusive no merge de volta.** Depois da release ou do hotfix, a `main` volta por uma branch `chore/back-merge-X.Y.Z`; a checagem recusa PR direto da `main`, que nunca estaria atualizada com a `develop`.
- **Dependabot mensal.** O modelo passa de semanal para mensal; atualização de segurança continua chegando na hora.

#### Corrigido
- **O escopo `standards` passa a ser aceito por padrão.** O PR de atualização que o próprio padrão orienta (`chore(standards): sync to vX.Y.Z`) era recusado na checagem de título em projeto que não tivesse acrescentado o escopo à mão. O modelo do `.standards.json` já traz o escopo, e o `install.sh` o acrescenta à lista dos projetos que já existem, sem mexer nos outros (#23).
- **Os testes das travas não dependem mais do GitHub.** O `test-guard-bash.sh` consultava o PR #99 de verdade e falhava em repositório onde ele existe com base `develop`; agora um `gh` simulado responde cada caso (#19).
- **Comando muito longo não escapa mais das travas.** Um `git push origin main` no começo de um comando de dezenas de KB passava sem ser visto pelo `guard-bash.sh` (#19).

### 🇺🇸 English

#### Added
- **Agents are no longer authors or co-authors.** The `standards` check refuses commits authored by an agent, `Co-Authored-By` lines from Claude, Codex, Copilot and the like, "Generated with …" footers and session links, in commits and in the PR body. The footer Claude's cloud sessions add to PR bodies on their own only warns. Human co-authors and commits by bots such as Dependabot still pass. `install.sh` turns attribution off in `.claude/settings.json` and creates `.codex/config.toml`. **When updating a project:** an open PR with such commits needs its messages rewritten; merged history does not change.
- **Merges need green CI, enforced by GitHub.** `rulesets.sh` now requires, on `develop` and `main`, the checks in `requiredChecks` (new in `.standards.json`) to pass and the branch to be up to date, and fixes the method: merge commit into `develop`, squash into `main`. Before applying, it checks that the latest PR has every listed check, because requiring one that never runs would block every PR.
- **Mistakes show up before the push.** The git hooks `commit-msg` and `pre-push`, in `.standards/hooks/`, apply CI's rules on the machine: subject, authorship, branch name, signature and documents; a push to `main` or `develop` is refused. The installer and the agent's session start turn them on in each clone (by hand: `.standards/git-hooks.sh`), without replacing hooks the clone already uses.
- **The agent can no longer go around the protections.** `guard-bash.sh` refuses merging a PR with a check red or running, `gh pr merge --admin`, `--no-verify` and merges or commits through the GitHub API, and asks before changing rulesets, `core.hooksPath` or `commit.gpgsign`. An unsigned local commit is still allowed; `pre-push` keeps it from leaving the machine.

#### Changed
- **CI runs on the PR only.** The seeded `ci.yml` loses the push trigger, which repeated what the PR had already tested, and gains a `changes` job: documentation-only PRs and the merge back of `main` skip `verify`. **When updating a project:** `ci.yml` belongs to the project; bring the change into it, fill in `requiredChecks` and only then run `rulesets.sh`.
- **`develop` only changes through a PR, the merge back included.** After a release or hotfix, `main` comes back through a `chore/back-merge-X.Y.Z` branch; the check refuses a PR straight from `main`, which would never be up to date with `develop`.
- **Monthly Dependabot.** The template goes from weekly to monthly; security updates still arrive at once.

#### Fixed
- **The `standards` scope is accepted by default.** The update PR the standard itself recommends (`chore(standards): sync to vX.Y.Z`) was refused by the title check in projects that had not added the scope by hand. The `.standards.json` template now has it, and `install.sh` adds it to the list of existing projects, leaving the others alone (#23).
- **The guard tests no longer depend on GitHub.** `test-guard-bash.sh` looked up the real PR #99 and failed in repositories where it exists with base `develop`; a stub `gh` now answers each case (#19).
- **A very long command no longer slips past the guards.** A `git push origin main` at the start of a command tens of KB long went unseen by `guard-bash.sh` (#19).

## [0.4.0] - 2026-12-07

### 🇧🇷 Português

#### Adicionado
- **O Dependabot espera 7 dias antes de propor uma versão.** O modelo do `dependabot.yml` traz `cooldown: default-days: 7` em todo bloco, e a checagem `standards` (`check.sh dependabot`, também no `all-local`) recusa bloco sem o cooldown ou com menos dias. Uma release quebrada ou comprometida tem uma semana para ser descoberta antes de chegar ao projeto; atualização de segurança não espera. Como o `dependabot.yml` é do projeto, quem sincroniza para esta versão acrescenta o bloco em cada ecossistema.

### 🇺🇸 English

#### Added
- **Dependabot waits 7 days before proposing a version.** The `dependabot.yml` template has `cooldown: default-days: 7` in every block, and the `standards` check (`check.sh dependabot`, also in `all-local`) refuses a block without the cooldown or with fewer days. A broken or compromised release gets a week to be found before it reaches the project; security updates don't wait. Since `dependabot.yml` belongs to the project, syncing to this version means adding the block to each ecosystem.

## [0.3.1] - 2026-11-27

### 🇧🇷 Português

#### Corrigido
- **`install.sh --here` num repositório criado do `project-template`.** O modelo do `standards.yml` passa a ir junto para os projetos, e as skills vêm sempre do `diego-castilho/dev-standards` (ou de `STANDARDS_REPO`), não do repositório citado no `.standards.json` do projeto. Antes, o `--here` falhava sem o modelo e tentava instalar as skills do próprio projeto.

#### Documentação
- **Projeto novo começa pelo `project-template`**, o padrão já instalado na versão mais recente.

### 🇺🇸 English

#### Fixed
- **`install.sh --here` in a repository made from `project-template`.** The `standards.yml` template now travels to projects, and the skills always come from `diego-castilho/dev-standards` (or `STANDARDS_REPO`), not from the repository named in the project's `.standards.json`. Before, `--here` failed without the template and tried to install the skills from the project itself.

#### Documentation
- **A new project starts from `project-template`**, the standard already installed at the latest version.

## [0.3.0] - 2026-11-27

### 🇧🇷 Português

#### Adicionado
- **O `verify` confere o modelo do `standards.yml`.** O Dependabot atualiza os workflows mas não o modelo que o instalador copia; se o `actions/checkout` dos dois divergir, o `verify` falha.
- **Checagens como action composta.** `diego-castilho/dev-standards/check@vX.Y.Z` roda as regras "Auto" a partir da própria cópia do `check.sh`; o `standards.yml` dos projetos passa a ser gerado com a tag da versão e não é mais cópia do workflow. **Ao atualizar um projeto:** rode `gh actions-lock` de novo e, se as Actions forem restritas, libere `diego-castilho/dev-standards/check@*`.
- **Lockfile de Actions e Dependabot.** Toda action fica fixada num commit em `.github/workflows/actions.lock` (`gh actions-lock`), conferido pela checagem `standards` em todo PR. O `.github/dependabot.yml` semeado abre um PR por ecossistema e semana, minor e patch agrupados, na `develop`, com título `chore(deps): …`. **Ao atualizar um projeto:** rode `gh actions-lock` e commite o lockfile.
- **Tipos de issue e campo Priority nativos.** `.standards/issue-types.sh setup` cria ou atualiza na conta (ou organização) os tipos `Bug`, `Feature`, `Task`, `Docs` e `Question` e o campo Priority (`Urgent`, `High`, `Medium`, `Low`), a partir de `.standards/issue-types.json`. `migrate` copia as labels antigas (`type:*`, `priority:*`, `bug`, `enhancement`…) para tipo e Priority sem tirar label nem sobrescrever o que já foi definido; `priority` define a prioridade de uma issue, que o `gh` não faz.
- **Formulários de documentação e de pergunta**, e todo formulário de issue já define o tipo.
- **ADR-0001: recursos nativos do GitHub primeiro.** Registra, a partir da leitura da documentação do GitHub e do manual do `gh`, o que o padrão passa a usar de nativo (tipos e campos de issue, dependências, sub-issues, rulesets, releases imutáveis, Projects, milestones, topics, stacked PRs, composite action, lockfile de Actions) e o que continua script, com o motivo. O resumo da leitura fica em `docs/referencias/github-nativo.md`.
- **Mapa visual das regras** em `docs/REGRAS.md`, com diagramas Mermaid que o GitHub desenha: onde vive cada regra, o ciclo de uma mudança, o gitflow com hotfix, branches, commits, PR e merge, release, hotfix, o ciclo de vida de uma issue, os pedidos entre repositórios, o trabalho com agentes e as travas. Cada regra diz como é garantida e aponta para a sua fonte. O instalador leva o mapa aos projetos, com uma seção própria no fim que o sync não altera.

#### Alterado
- **Mapa de regras da 0.3.0.** O `docs/REGRAS.md` passa a mostrar os rulesets do GitHub ao lado dos hooks (em repositório privado, com GitHub Pro), a action `check`, os tipos de issue e o Priority, os Projects com as colunas e automações, o merge na `develop` pelo título do PR, a regra de assinatura sem contorno e uma seção nova de dependências e Actions.
- **Merge na `develop` sem `--subject`.** O merge commit leva o título e a descrição do PR, por configuração do repositório que o `rulesets.sh` passa a aplicar, em vez de "Merge pull request #N from …".
- **Assinatura sem contorno.** O `CLAUDE.md` proíbe criar commit pela API, pela web ou com outra chave quando a assinatura do mantenedor falha; o agente para e pede a aprovação. Só automação em workflow sai pela API. Os commits dos #9 e #10 foram criados pela API antes desta regra.
- **Skills instaladas com `gh skill`.** O instalador instala `/release`, `/hotfix` e `/xrepo` com `gh skill install`, fixadas na tag da versão, em vez de copiá-las; `gh skill list` e `gh skill update` passam a saber de onde vieram. Sem `gh skill`, ou antes de a tag existir, elas são copiadas como antes.
- **PRs empilhados com `gh stack`.** O contorno manual (trocar base, fechar e reabrir, recriar branch) sai; a pilha é criada, enviada e mergeada de baixo para cima pela extensão `github/gh-stack`, com CI em cada PR e commits rebaseados assinados.
- **`actions/checkout` 7.0.1** nos workflows e no modelo do `standards.yml` (era 4.4.0). A v7 recusa checkout de PR de fork em `pull_request_target` e `workflow_run`, que o padrão não usa.
- **Labels `type:*` e `priority:*` saem do padrão.** `labels.sh --prune` só apaga uma delas quando todas as suas issues já têm tipo ou Priority; `type:contract` vira a label `contract`. As skills `/hotfix`, `/release` e `/xrepo` abrem issue com `--type` e definem a prioridade pelo script. **Ao atualizar um projeto:** rode `issue-types.sh setup` uma vez por conta, `issue-types.sh migrate` em cada repositório e só depois `labels.sh --prune`.
- **README genérico.** A abertura do README explica o que o projeto é e o que cobre, sem jargão de quem o criou.
- **Repositório público, com histórico recomeçado.** O padrão passa a viver num repositório público, e o anterior fica privado e arquivado. O histórico começa num commit de importação para não publicar e-mail pessoal nem nomes de projetos privados; as versões 0.1.0 e 0.2.0 continuam descritas abaixo.

### 🇺🇸 English

#### Added
- **`verify` checks the `standards.yml` template.** Dependabot updates the workflows but not the template the installer copies; if their `actions/checkout` differ, `verify` fails.
- **Checks as a composite action.** `diego-castilho/dev-standards/check@vX.Y.Z` runs the "Auto" rules from its own copy of `check.sh`; a project's `standards.yml` is now generated with the version tag instead of being a copy of the workflow. **When updating a project:** run `gh actions-lock` again and, if Actions are restricted, allow `diego-castilho/dev-standards/check@*`.
- **Actions lockfile and Dependabot.** Every action is pinned to a commit in `.github/workflows/actions.lock` (`gh actions-lock`), verified by the `standards` check on every PR. The seeded `.github/dependabot.yml` opens one PR per ecosystem and week, minor and patch grouped, into `develop`, titled `chore(deps): …`. **When updating a project:** run `gh actions-lock` and commit the lockfile.
- **Native issue types and Priority field.** `.standards/issue-types.sh setup` creates or updates, on the account (or organization), the `Bug`, `Feature`, `Task`, `Docs` and `Question` types and the Priority field (`Urgent`, `High`, `Medium`, `Low`), from `.standards/issue-types.json`. `migrate` copies the old labels (`type:*`, `priority:*`, `bug`, `enhancement`…) into type and Priority without removing labels or overwriting what is already set; `priority` sets an issue's priority, which `gh` cannot do.
- **Docs and question issue forms**, and every issue form now sets the issue type.
- **ADR-0001: native GitHub features first.** Records, from a read of GitHub's documentation and the `gh` manual, what the standard now uses natively (issue types and fields, dependencies, sub-issues, rulesets, immutable releases, Projects, milestones, topics, stacked PRs, a composite action, the Actions lockfile) and what stays a script, and why. The reading summary lives in `docs/referencias/github-nativo.md`.
- **Visual map of the rules** in `docs/REGRAS.md`, with Mermaid diagrams GitHub renders: where each rule lives, a change's lifecycle, gitflow with hotfix, branches, commits, PRs and merges, release, hotfix, an issue's lifecycle, cross-repo requests, working with agents and the guards. Each rule says how it is enforced and points to its source. The installer ships the map to projects, with a project section at the end that the sync leaves alone.

#### Changed
- **Rules map for 0.3.0.** `docs/REGRAS.md` now shows GitHub rulesets next to the hooks (GitHub Pro for private repositories), the `check` action, issue types and Priority, the Projects with their columns and automations, merging into `develop` by the PR title, the no-workaround signing rule and a new dependencies and Actions section.
- **Merging into `develop` without `--subject`.** The merge commit takes the PR title and body, through a repository setting that `rulesets.sh` now applies, instead of "Merge pull request #N from …".
- **No way around signing.** `CLAUDE.md` forbids creating a commit through the API, the web or another key when the maintainer's signature fails; the agent stops and asks for approval. Only workflow automation goes through the API. The commits of #9 and #10 were created through the API before this rule.
- **Skills installed with `gh skill`.** The installer installs `/release`, `/hotfix` and `/xrepo` with `gh skill install`, pinned to the version tag, instead of copying them; `gh skill list` and `gh skill update` now know where they came from. Without `gh skill`, or before the tag exists, they are copied as before.
- **Stacked PRs with `gh stack`.** The manual workaround (changing bases, closing and reopening, recreating branches) is gone; the stack is created, submitted and merged bottom-up by the `github/gh-stack` extension, with CI on each PR and signed rebased commits.
- **`actions/checkout` 7.0.1** in the workflows and in the `standards.yml` template (was 4.4.0). v7 refuses to check out fork PRs on `pull_request_target` and `workflow_run`, which the standard does not use.
- **The `type:*` and `priority:*` labels leave the standard.** `labels.sh --prune` deletes one only when all its issues already have a type or a Priority; `type:contract` becomes the `contract` label. The `/hotfix`, `/release` and `/xrepo` skills open issues with `--type` and set the priority through the script. **When updating a project:** run `issue-types.sh setup` once per account, `issue-types.sh migrate` in each repository, and only then `labels.sh --prune`.
- **A generic README.** The README opening explains what the project is and what it covers, without its author's shorthand.
- **Public repository, with a fresh history.** The standard now lives in a public repository, and the previous one stays private and archived. History starts at an import commit so that no personal email or private project name is published; versions 0.1.0 and 0.2.0 are still described below.

## [0.2.0] - 2026-11-22

### 🇧🇷 Português

#### Adicionado
- **Skill `/xrepo`** para pedidos entre repositórios irmãos: caixa de entrada, abrir pedido no outro repo, tratar pedido recebido e verificar o que o outro lado resolveu, com os comandos `gh` e parada antes de escrever no outro repositório. Esses comandos viviam só no `CLAUDE.md` do projeto de origem.
- **`check.sh docs`:** o CI recusa IP de rede privada (RFC 1918) em Markdown. Endereços de documentação (RFC 5737) passam.
- **`verifyRunsIn: "local"`** no `.standards.json`, para projetos cujo `verify` só roda numa máquina específica (Xcode num Mac): o CI pula o passo e o resultado vai na Verificação do PR. E `docs.auditDir`, para a pasta dos registros de auditoria.
- **`install.sh --replace-hooks`**, que tira os hooks de guarda anteriores do projeto antes de pôr os do padrão; sem a opção, o instalador lista os hooks que vão rodar junto.

#### Alterado
- **Commits medidos contra o histórico real dos projetos que usam o padrão.** O assunto mira 72 caracteres e só é recusado acima de 100 (acima de 72, o CI avisa). O escopo é obrigatório em `feat`, `fix`, `perf` e `refactor` e opcional nos demais. Passam também os assuntos `release: vX.Y.Z` e `hotfix: vX.Y.Z`, que chegam à `develop` pelo merge de volta, e as branches `claude/…` e `dependabot/…`. Com as regras da 0.1.0, cerca de metade dos commits dos dois repositórios seria recusada.
- **Pendência nunca vive num `BACKLOG.md`** ou num plano: um documento pode agrupar pendências, mas cada item aberto aponta para a sua issue.
- **A conferência de assinatura aceita PGP**, que é como o GitHub assina os merges e squashes que faz.
- **O template xrepo passa a ser `xrepo-request.md`** e é do projeto depois de criado, porque cada repositório diz quem lhe manda pedidos.

#### Corrigido
- **O tipo `style` passa a ser aceito** nos commits, para formatação sem mudança de comportamento, como no Conventional Commits. A checagem recusava um `style(import): …` real de um projeto que usa o padrão.
- **`labels.sh` não tira mais label de issue.** Com `--prune` ele apagava `bug`, `enhancement` e `documentation`, que num projeto real classificavam 60 issues. Agora migra cada nome antigo para o do padrão (`bug` → `type:bug`, `enhancement` → `type:feature`, `documentation` → `type:docs`, `question` → `type:question`, `needs-decision` → `status:needs-decision`, `type:api-contract` → `type:contract`), renomeando ou passando cada issue e PR para a label nova antes de apagar a velha, e o `--prune` só remove padrões do GitHub sem uso. `--dry-run` mostra o plano.
- **`rulesets.sh` num repositório privado sem GitHub Pro.** A listagem dos rulesets responde 403 com uma mensagem de erro, e o script tomava essa mensagem como o id de um ruleset e tentava um `PUT` numa URL inválida. Agora ele confere antes se os rulesets estão disponíveis e, se não estiverem, diz que exigem GitHub Pro e para.
- **O escopo `changelog` passa a ser aceito** no `.standards.json` padrão e neste repositório. A ordem spec → implementação → changelog produz um commit só de CHANGELOG, e a checagem de PR o recusava.

### 🇺🇸 English

#### Added
- **`/xrepo` skill** for requests between sibling repositories: the inbox, opening a request in the other repo, handling one that arrived and verifying what the other side resolved, with the `gh` commands and a stop before writing to the other repository. These commands lived only in the original project's `CLAUDE.md`.
- **`check.sh docs`:** CI rejects private network addresses (RFC 1918) in Markdown. Documentation addresses (RFC 5737) pass.
- **`verifyRunsIn: "local"`** in `.standards.json`, for projects whose `verify` only runs on a specific machine (Xcode on a Mac): CI skips the step and the result goes in the PR's Verification section. And `docs.auditDir`, for the audit records folder.
- **`install.sh --replace-hooks`**, which removes the project's earlier guard hooks before adding the standard ones; without it the installer lists the hooks that will run alongside.

#### Changed
- **Commit rules measured against the real history of the projects that use the standard.** The subject aims at 72 characters and is only rejected above 100 (above 72, CI warns). A scope is required in `feat`, `fix`, `perf` and `refactor` and optional in the others. The `release: vX.Y.Z` and `hotfix: vX.Y.Z` subjects, which reach `develop` through the merge back, pass too, as do `claude/…` and `dependabot/…` branches. Under the 0.1.0 rules about half the commits of both repositories would be rejected.
- **Pending work never lives in a `BACKLOG.md`** or a plan: a document may group pending work, but each open item points to its issue.
- **The signature check accepts PGP**, which is how GitHub signs the merges and squashes it makes.
- **The xrepo template becomes `xrepo-request.md`** and belongs to the project once created, because each repository says who sends it requests.

#### Fixed
- **The `style` type is now accepted** in commits, for formatting with no behavior change, as in Conventional Commits. The check rejected a real `style(import): …` from a project that uses the standard.
- **`labels.sh` no longer takes labels off issues.** With `--prune` it deleted `bug`, `enhancement` and `documentation`, which classified 60 issues in a real project. It now migrates each old name to the standard one (`bug` → `type:bug`, `enhancement` → `type:feature`, `documentation` → `type:docs`, `question` → `type:question`, `needs-decision` → `status:needs-decision`, `type:api-contract` → `type:contract`), renaming it or moving each issue and PR to the new label before deleting the old one, and `--prune` only removes unused GitHub defaults. `--dry-run` shows the plan.
- **`rulesets.sh` on a private repository without GitHub Pro.** Listing rulesets answers 403 with an error message, and the script took that message for a ruleset id and tried a `PUT` on an invalid URL. It now checks first whether rulesets are available and, if not, says they need GitHub Pro and stops.
- **The `changelog` scope is now accepted** in the default `.standards.json` and in this repository. The spec → implementation → changelog order produces a CHANGELOG-only commit, and the PR check rejected it.

## [0.1.0] - 2026-11-22

### 🇧🇷 Português

#### Adicionado
- **O processo, num lugar só.** `CONTRIBUTING.md` (EN) e `CONTRIBUTING.pt-BR.md` (PT), com as mesmas seções: princípios, onde vive cada regra, gitflow com `main` e `develop`, nomes de branch, PRs empilhados, Conventional Commits com escopo e a seção do CHANGELOG de cada tipo, PRs, merge, release, **hotfix** (que não existia nas regras de origem), SemVer, CHANGELOG bilíngue, issues e labels, coordenação entre repositórios, documentação, ADR, auditorias, dados sensíveis e idiomas.
- **Regras de agente** no `CLAUDE.md`: início de sessão, paradas obrigatórias, conversas em paralelo em worktrees e commits feitos com o mantenedor ausente.
- **Configuração por projeto** em `.standards.json`: escopos, `verify`, arquivos de versão, gates de release, produção, repositórios irmãos e dados sensíveis.
- **Travas do agente** (`.claude/hooks/`): bloqueiam push na `main`, force-push na `develop` e merge de PR com base `main` que não seja de release ou de hotfix; pedem confirmação antes de tag, GitHub Release, produção, remoções, drop no banco e escrita em outro repositório. Funcionam no Linux e no macOS. Testes em `.standards/test-guard-bash.sh`.
- **Skills `/release` e `/hotfix`**, com as paradas de cada passo.
- **Checagem de PR** (`standards.yml`): formato e base da branch, título, assunto de cada commit e paridade das seções EN/PT. A mesma lógica roda local em `.standards/check.sh`.
- **Taxonomia única de labels** com prefixos (`type:*`, `priority:*`, `status:*`), criada por `.standards/labels.sh`; **rulesets** de `main` e `develop` e `develop` como branch padrão, por `.standards/rulesets.sh`.
- **Formulários de issue** (bug, funcionalidade, tarefa, pedido entre repositórios), issue em branco desligada, template de PR e de ADR.
- **Instalador** `.standards/install.sh`: finaliza um repositório criado do template (`--here`), adota o padrão num projeto existente ou o atualiza (`--into`), trocando só os blocos gerenciados nos Markdown.

### 🇺🇸 English

#### Added
- **The process, in one place.** `CONTRIBUTING.md` (EN) and `CONTRIBUTING.pt-BR.md` (PT), with the same sections: principles, where each rule lives, gitflow with `main` and `develop`, branch names, stacked PRs, Conventional Commits with scopes and each type's CHANGELOG section, PRs, merge, release, **hotfix** (missing from the original rules), SemVer, a bilingual CHANGELOG, issues and labels, cross-repository coordination, documentation, ADRs, audits, sensitive data and languages.
- **Agent rules** in `CLAUDE.md`: session start, mandatory stops, parallel conversations in worktrees and commits made while the maintainer is away.
- **Per-project configuration** in `.standards.json`: scopes, `verify`, version files, release gates, production, sibling repositories and sensitive data.
- **Agent guards** (`.claude/hooks/`): block pushes to `main`, force-pushes to `develop` and merging a `main`-based PR that is neither a release nor a hotfix; ask before tags, GitHub Releases, production, deletions, database drops and writes to another repository. They work on Linux and macOS. Tests in `.standards/test-guard-bash.sh`.
- **`/release` and `/hotfix` skills**, with the stops at each step.
- **PR checks** (`standards.yml`): branch format and base, title, every commit subject and EN/PT section parity. The same logic runs locally in `.standards/check.sh`.
- **A single label taxonomy** with prefixes (`type:*`, `priority:*`, `status:*`), created by `.standards/labels.sh`; **rulesets** for `main` and `develop`, and `develop` as the default branch, through `.standards/rulesets.sh`.
- **Issue forms** (bug, feature, task, cross-repo request), blank issues disabled, PR and ADR templates.
- **Installer** `.standards/install.sh`: finalizes a repository created from the template (`--here`), adopts the standard in an existing project or updates it (`--into`), replacing only the managed blocks in Markdown files.
