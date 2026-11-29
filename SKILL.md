---
name: vps-download
description: Baixa arquivos para esta VPS. Links HTTP(S)/FTP vão direto pelo aria2c; magnets, arquivos .torrent e info-hashes passam pela conta TorBox do usuário e depois chegam à VPS pelo aria2c. Use quando o usuário pedir para baixar, puxar, salvar ou colocar na VPS um link, magnet, torrent ou hash (ex.: "baixa isso", "manda pro TorBox", "download this to the server"), ou perguntar pelo andamento, resultado, cancelamento ou retomada de um download.
---

# Downloads para a VPS

Use sempre o comando `~/.local/bin/vps-download`. Ele decide sozinho entre o download direto e o TorBox. Cada pedido vira um job em segundo plano, que continua mesmo se esta sessão acabar. Os arquivos que já existem no destino são preservados: o arquivo novo recebe ` (2)` no nome. Não chame o `aria2c` nem a API do TorBox diretamente, e nunca baixe um torrent direto na VPS.

## Baixar

```bash
~/.local/bin/vps-download add 'FONTE' --wait 90
```

- Coloque cada fonte entre aspas simples, porque magnets e URLs têm `&`. Várias fontes no mesmo comando viram vários jobs.
- Fontes aceitas: link `http(s)://` ou `ftp://`, `magnet:?...`, caminho de um `.torrent` (por exemplo, um anexo do chat), link terminado em `.torrent` ou info-hash de 40 caracteres.
- O destino padrão é `~/downloads`. Só use `--dir PASTA` se o usuário pedir outro lugar.
- `--cached-only` usa o TorBox apenas se o torrent já estiver em cache. Assim o job não ocupa uma vaga nem espera o download.
- `--http` baixa o próprio arquivo `.torrent`, em vez do conteúdo dele.
- O `--wait` só define quanto tempo o comando espera; depois disso o download continua. Configure o tempo limite da sua ferramenta de terminal para pelo menos o valor do `--wait` mais 30 s.

## Acompanhar e responder ao usuário

- `~/.local/bin/vps-download wait ID --timeout 90` espera mais e mostra o resultado. Rode de novo enquanto o usuário quiser aguardar.
- `~/.local/bin/vps-download status` lista os jobs recentes. `status ID` mostra os detalhes de um job, e `--json` gera a saída para scripts.
- **Concluído:** informe o caminho e o tamanho de cada arquivo exatamente como o comando mostrar. Repita as linhas `Aviso:`, por exemplo quando o arquivo é uma página HTML ou o TorBox o marcou como infectado.
- **Em andamento:** informe a fase (TorBox baixando X% ou transferindo para a VPS) e o ID do job, para o usuário perguntar depois.
- **Falhou ou foi interrompido:** mostre a mensagem de erro. `log ID` mostra os detalhes, e `resume ID` retoma do ponto onde parou. Se a VPS reiniciar, os jobs interrompidos são retomados sozinhos.

## Outros comandos

- `~/.local/bin/vps-download cancel ID` para o job e apaga os arquivos parciais. Com `--remove-torbox`, também apaga o torrent da conta TorBox; isso funciona até em jobs concluídos, se o usuário pedir para limpar a conta.
- `~/.local/bin/vps-download doctor` confere o aria2c, o systemd, o espaço em disco e a chave do TorBox.

## Chave do TorBox

A chave fica em `~/.config/vps-download/torbox_api_key`. Nunca leia, imprima ou peça a chave no chat. Se ela faltar ou o TorBox a recusar (`BAD_TOKEN`):

- se o host oferecer uma ferramenta de segredos, como o `request_secret` do T3 com entrega em arquivo, peça a chave por ela e rode `~/.local/bin/vps-download torbox-key < "$ARQUIVO"`;
- caso contrário, peça ao usuário para rodar `~/.local/bin/vps-download torbox-key` no terminal. A chave aparece em https://torbox.app/settings.

## Sandbox

Se o comando falhar por falta de rede ou de permissão de escrita, o bloqueio vem do sandbox do agente. Peça permissão elevada para rodar o `vps-download`.
