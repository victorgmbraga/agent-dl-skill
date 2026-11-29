# agent-dl-skill

Skill `vps-download` para agentes de código (Claude Code, OpenCode, Codex, Pi, Antigravity) baixarem arquivos para uma VPS.

- **Links HTTP(S)/FTP** são baixados direto pelo `aria2c`.
- **Magnets, arquivos `.torrent` e info-hashes** vão para a sua conta [TorBox](https://torbox.app). Quando o TorBox termina, o `aria2c` traz os arquivos para a VPS. Nenhum tráfego BitTorrent sai da VPS.

Os downloads rodam em segundo plano (unidades `systemd --user`), sobrevivem ao fim da sessão do agente e são retomados depois de um reboot. Os arquivos vão para `~/downloads` e nunca sobrescrevem um existente: o novo recebe ` (2)` no nome.

## Requisitos

- Linux com Python 3.10+ (só biblioteca padrão) e `aria2c`
- `systemd --user` com lingering habilitado (`loginctl enable-linger $USER`) para os downloads sobreviverem ao fim da sessão
- Conta TorBox, só para torrents e magnets

## Instalação

```sh
git clone git@github.com:victorgmbraga/agent-dl-skill.git ~/workspaces/agent-dl-skill
~/workspaces/agent-dl-skill/install.sh
```

O `install.sh`:

- cria `~/.local/bin/vps-download` apontando para `scripts/vps-download`;
- liga `~/.agents/skills/vps-download` a esta pasta (Pi);
- copia o `SKILL.md` para `~/.claude/skills` (Claude Code e OpenCode), `~/.codex/skills` (Codex) e `~/.gemini/config/skills` (Antigravity);
- habilita `vps-download-resume.service`, que retoma downloads interrompidos no boot.

Rode o `install.sh` de novo sempre que editar o `SKILL.md`.

## Chave do TorBox

A chave fica em `~/.config/vps-download/torbox_api_key` (permissão 600), **fora deste repositório**. Para configurar, pegue a chave em https://torbox.app/settings e rode:

```sh
~/.local/bin/vps-download torbox-key
```

O comando lê a chave da entrada padrão e a valida no TorBox antes de salvar.

## Uso

Peça a um agente "baixa isso na VPS: <link ou magnet>", ou use o comando direto:

```sh
vps-download add 'magnet:?xt=urn:btih:...' --wait 90
vps-download status
vps-download wait ID
vps-download resume ID
vps-download cancel ID [--remove-torbox]
vps-download log ID
vps-download doctor
```

`vps-download --help` lista todas as opções.

## Variáveis de ambiente

| Variável | Padrão |
| --- | --- |
| `VPS_DOWNLOAD_DIR` | `~/downloads` |
| `VPS_DOWNLOAD_STATE_DIR` | `~/.local/state/vps-download` |
| `VPS_DOWNLOAD_CONFIG_DIR` | `~/.config/vps-download` |
| `VPS_DOWNLOAD_TORBOX_API` | `https://api.torbox.app/v1/api` |
