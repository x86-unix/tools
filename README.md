# tools

Value Domain DNS 管理ツール集。

## スクリプト一覧

### update-vd-dns.sh

DDNSスクリプト。対象ホストのAレコードを現在のグローバルIPで自動更新する。

- IPが変わっていなければスキップ
- cron で1時間ごとに実行: `0 * * * * /home/unixadmin/tools/update-vd-dns.sh >> /home/unixadmin/tools/update-vd-dns.log 2>&1`

### vd-dns-auth-hook.sh / vd-dns-cleanup-hook.sh

certbot の DNS-01 チャレンジ用フックスクリプト。Let's Encrypt SSL証明書の自動更新に使用。

- Value Domain API で `_acme-challenge` TXTレコードを自動追加・削除
- certbot の systemd timer で自動実行

## 前提条件

- `python3`, `curl` が必要
- `/home/unixadmin/.env-valuedomain-key` に以下を設定:

```
VALUEDOMAIN_API_KEY=<your-api-key>
VALUEDOMAIN_DOMAIN=<your-domain>
```
