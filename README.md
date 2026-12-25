# pg-tiered-tsdb

PostgreSQL の拡張として動く、汎用の時系列データベースです（Rust と pgrx で作る予定）。TimescaleDB の考え方を継ぎ、開発が終わった Promscale の機能（Prometheus の remote write・remote read・PromQL）を引き継ぎます。データを古さや種類で保存先（記憶装置）ごとに分けて持てることを目指しています。

## いまの状態

実装の前で、要求をまとめている段階です。すべての要求は下書き（draft）で、最初のリリースには priority が wont のもの以外をすべて入れます。

- 要求の正本: [`spec/requirements.cue`](spec/requirements.cue)（CUE）
- 書き出したもの: [`docs/requirements/requirements.yaml`](docs/requirements/requirements.yaml)、一覧と関係図は [`docs/requirements/generated/`](docs/requirements/generated/)
- 用語: [`docs/requirements/glossary.yaml`](docs/requirements/glossary.yaml)

## 要求の検査

```
cue fmt ./spec/... && cue vet -c ./spec/...
cue export ./spec/... --out yaml > docs/requirements/requirements.yaml
python3 scripts/reqctl.py validate --strict
python3 scripts/reqctl.py generate
```

## ライセンス

[Apache License 2.0](LICENSE)
