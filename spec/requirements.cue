package spec

// pg-tiered-tsdb の要求（すべて status: draft、実装前）。
// TimescaleDB の考え方を継ぐ PostgreSQL 拡張で、Promscale の機能を引き継ぐ汎用の時系列DB。
// 最初のリリースには、priority が wont のもの以外をすべて入れる。
//
// rationale.source の書き方:
//   「作者の決定（日付）」…作者が決めたこと
//   「作者の決定（日付）。内訳や言い方の一部は Claude による」…作者の決定に、Claude が内訳や言い方を足したもの
//   「作者が任せた範囲で Claude が決めた（日付）」…作者が細かい点を任せ、中身は Claude が決めたもの
//   「Claude の提案（日付）」…Claude の提案で、作者がまだ確かめていないもの
// 設計は実装のプルリクエストの本文に書き、ここには設計が満たすべき要求と理由だけを書く。

stories: [
	{
		id:      "US-001"
		as_a:    "Prometheus で監視を運用する人"
		i_want:  "remote write で送ったメトリクスを PostgreSQL ベースの時系列DBに保存し、PromQL で読みたい"
		so_that: "Promscale の開発終了後も、監視データを PostgreSQL に一元化して使い続けられる"
		status:  "draft"
		rationale: {
			source: "作者の決定（2026-10-18）"
		}
	},
	{
		id:      "US-002"
		as_a:    "手元のサーバーで時系列データを長く貯める運用者"
		i_want:  "記憶装置の速さや用途に合わせて、どのデータをどの保存先に置くかを決めたい（例: 直近は SSD、古いデータは HDD）"
		so_that: "容量・読み出しの速さ・書き込みの騒音の釣り合いを、自分の環境に合わせて取れる"
		status:  "draft"
		rationale: {
			source: "作者の決定（2026-12-08、2026-12-22、2026-12-23）"
		}
	},
	{
		id:      "US-003"
		as_a:    "時系列DBを運用する人"
		i_want:  "1台のノードが止まっても、書き込みと読み出しを続けたい"
		so_that: "監視や記録が障害で途切れない"
		status:  "draft"
		rationale: {
			source: "作者の決定（2026-10-18）"
		}
	},
	{
		id:      "US-004"
		as_a:    "メトリクス以外の時系列を扱う開発者"
		i_want:  "同じ基盤に時系列を保存し、普通のテーブルと SQL で結合したい"
		so_that: "用途ごとに別の時系列DBを立てずに済む"
		status:  "draft"
		rationale: {
			source: "作者の決定（2026-10-18）"
		}
	},
	{
		id:      "US-005"
		as_a:    "このソフトウェアの利用者・貢献者"
		i_want:  "Apache 2.0 のもとで使い、改変し、再配布したい"
		so_that: "ライセンスの制約を気にせず自分の環境や製品に組み込める"
		status:  "draft"
		rationale: {
			source: "作者の決定（2026-10-18）"
		}
	},
	{
		id:      "US-006"
		as_a:    "限られたハードウェアで動かす運用者"
		i_want:  "16 vCPU・32GB RAM の機械でも、同じ機械の TimescaleDB と同等以上の性能で動かしたい"
		so_that: "大きな機械を用意しなくても実用の規模で使える"
		status:  "draft"
		rationale: {
			source: "作者の決定（2026-10-19）"
		}
	},
]

requirements: [
	{
		id:        "REQ-0001"
		title:     "PostgreSQL の拡張として動く"
		statement: "システムは、PostgreSQL の拡張として動作し、時系列の機能を PostgreSQL に加えなければならない"
		type:      "constraint"
		status:    "draft"
		priority:  "must"
		stories:   ["US-004"]
		rationale: {
			why:        "既存のRDBを時系列DBへ拡張するという TimescaleDB の考え方を継ぎ、普通のテーブルと同じ場所で扱えるようにするため"
			source:     "作者の決定（2026-10-18）"
			decided_at: "2026-10-18"
			tradeoff:   ""
		}
		asserts: [
			{
				key:   "arch.base"
				value: "postgresql-extension"
			},
		]
	},
	{
		id:        "REQ-0002"
		title:     "TimescaleDB との互換は持たない"
		statement: "システムは、TimescaleDB の API 互換レイヤーと移行ツールを提供しなければならない（MoSCoW の wont: 今回は作らない）"
		type:      "constraint"
		status:    "draft"
		priority:  "wont"
		rationale: {
			why:        "互換を保つと TimescaleDB の弱点（チャンクをまたぐ更新や外部キーの制約）の原因になった作り方を引き継いでしまうため"
			source:     "作者の決定（2026-10-18）。内訳や言い方の一部は Claude による"
			decided_at: "2026-10-18"
			tradeoff:   ""
		}
	},
	{
		id:        "REQ-0003"
		title:     "Apache 2.0 で公開する"
		statement: "システムは、すべてのソースコードを Apache License 2.0 で公開しなければならない"
		type:      "constraint"
		status:    "draft"
		priority:  "must"
		stories:   ["US-005"]
		rationale: {
			why:        "利用者が制約なく使い、改変し、再配布できるようにするため"
			source:     "作者の決定（2026-10-18）"
			decided_at: "2026-10-18"
			tradeoff:   ""
		}
		asserts: [
			{
				key:   "license"
				value: "Apache-2.0"
			},
		]
	},
	{
		id:         "REQ-0004"
		title:      "ライセンスが合わないコードを取り込まない"
		statement:  "システムは、TimescaleDB の TSL と AGPL のコードを含まず、Apache 2.0 での公開と両立するライセンスのコードだけで構成されなければならない"
		type:       "constraint"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0003"]
		stories:    ["US-005"]
		rationale: {
			why:        "取り込むと Apache 2.0 で公開できなくなるため"
			source:     "Claude の提案（2026-10-18）"
			decided_at: "2026-10-18"
			tradeoff:   ""
		}
	},
	{
		id:        "REQ-0005"
		title:     "Prometheus の remote write を受け付ける"
		statement: "Prometheus から remote write でサンプルが送られた時、システムはそのサンプルを保存しなければならない"
		type:      "functional"
		status:    "draft"
		priority:  "must"
		stories:   ["US-001"]
		rationale: {
			why:        "Promscale の機能を引き継ぎ、Prometheus のデータを PostgreSQL に貯められるようにするため"
			source:     "作者の決定（2026-10-18、2026-12-22）"
			decided_at: "2026-10-18"
			tradeoff:   ""
		}
		terms: ["サンプル"]
	},
	{
		id:         "REQ-0006"
		title:      "保存を終えてから応答する"
		statement:  "HA 構成（主1台と複製先2台以上）で remote write を受け付けた時、システムはサンプルを書き込みを受けたノードで永続化し、複製先のノードのうちどれか1台が書き込みの記録を保存したことを確かめてから、送信元に成功を返さなければならない（1台だけで動かす時は、そのノードで永続化し終えてから返す）。SQL での書き込みと、圧縮や1日1回の移動のようなシステムの中の書き込みも、同じく複製先のどれか1台が保存したことを確かめてから完了としなければならない"
		type:       "quality"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0005"]
		stories:    ["US-001", "US-003"]
		rationale: {
			why:        "先に成功を返すと、障害時に送信元が再送せず、データが失われるため。監視のメトリクスが欠けると、後から状況を追いづらくなるため"
			source:     "作者の決定（2026-10-19、2026-12-23、2026-12-24）。一部は作者が任せた範囲で Claude が決めた"
			decided_at: "2026-12-23"
			tradeoff:   "待つぶん取り込みが遅くなる（REQ-0015 は試験運用で同期のまま測る）。「保存した」を複製先がディスクに書き終えた段階とするのは Claude の選択（PostgreSQL の同期レプリケーションの既定の段階）。複製先で読めるようになる段階ではない（読み出しの見え方は REQ-0023・0025 のとおり Pgpool-II の仕様に従う）。複製先が2台とも確かめられない時、PostgreSQL は時間切れなしで待ち続けるので、決めた時間でエラーにする（REQ-0039）。remote write 以外の書き込みにもかけるのは、普通の表や圧縮後のデータも、主が替わった時に失うべきではないため。主が替わっても失わないよう、受け取り済みの複製先を新しい主に選ぶ（REQ-0038）。待っている間に接続が切れると、書けているのに失敗に見え、送信元が送り直して同じデータが2度届きうる"
		}
	},
	{
		id:         "REQ-0007"
		title:      "PromQL で読める"
		statement:  "PromQL の問い合わせを受けた時、システムは保存したデータから結果を返さなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0005"]
		stories:    ["US-001"]
		rationale: {
			why:        "Grafana などの既存の Prometheus 向け道具から、そのまま見られるようにするため"
			source:     "作者の決定（2026-10-18、2026-12-22）。内訳や言い方の一部は Claude による"
			decided_at: "2026-10-18"
			tradeoff:   ""
		}
	},
	{
		id:         "REQ-0008"
		title:      "Prometheus の remote read に応える"
		statement:  "Prometheus から remote read の要求を受けた時、システムは該当する系列のサンプルを返さなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0005"]
		stories:    ["US-001"]
		rationale: {
			why:        "Promscale が提供していた読み出し経路を引き継ぎ、Prometheus 側から過去データを使えるようにするため"
			source:     "作者の決定（2026-10-18、2026-12-22）。内訳や言い方の一部は Claude による"
			decided_at: "2026-10-18"
			tradeoff:   "優先度を should から must にしたのは、次以降と作らないもの以外の要件を全部最初のリリースに入れると作者が決めたため（2026-12-26）"
		}
	},
	{
		id:         "REQ-0009"
		title:      "Prometheus の HA ペアの重複を取り除く"
		statement:  "同じ系列のサンプルが Prometheus の HA ペアの両方から送られた時、システムは片方だけを保存しなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0005"]
		stories:    ["US-001"]
		rationale: {
			why:        "両方を保存すると保存量が倍になり、集計結果も二重に数えられるため"
			source:     "作者の決定（2026-10-18、2026-12-22）。内訳や言い方の一部は Claude による"
			decided_at: "2026-10-18"
			tradeoff:   "優先度を should から must にしたのは、次以降と作らないもの以外の要件を全部最初のリリースに入れると作者が決めたため（2026-12-26）"
		}
	},
	{
		id:         "REQ-0010"
		title:      "時系列を普通のテーブルと結合できる"
		statement:  "利用者が SQL で問い合わせた時、システムは時系列データと通常のテーブルを1つの問い合わせで結合できなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0001"]
		stories:    ["US-004"]
		rationale: {
			why:        "メトリクス以外の時系列を同じ基盤で、属性データと合わせて分析できるようにするため"
			source:     "作者の決定（2026-10-18、2026-12-22）。内訳や言い方の一部は Claude による"
			decided_at: "2026-10-18"
			tradeoff:   ""
		}
	},
	{
		id:         "REQ-0011"
		title:      "時刻で区切って集計する関数を持つ"
		statement:  "利用者が時刻の幅を指定して集計した時、システムはその幅ごとに区切った集計結果を返さなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0001"]
		stories:    ["US-004"]
		rationale: {
			why:        "時系列の分析で最も使う操作を、利用者が毎回書かずに済むようにするため"
			source:     "Claude の提案（2026-10-18）"
			decided_at: "2026-10-18"
			tradeoff:   "優先度を should から must にしたのは、次以降と作らないもの以外の要件を全部最初のリリースに入れると作者が決めたため（2026-12-26）"
		}
	},
	{
		id:        "REQ-0012"
		title:     "ノード障害でも書き込みを続ける"
		statement: "書き込みを受けているノードが停止した時、システムは別のノードで書き込みの受け付けを自動で再開しなければならない（REQ-0038 の、最新のデータを受け取り済みだと確かめられない場合を除く）"
		type:      "quality"
		status:    "draft"
		priority:  "must"
		stories:   ["US-003"]
		rationale: {
			why:        "1台の障害で監視データの記録が止まらないようにするため"
			source:     "作者の決定（2026-10-18）"
			decided_at: "2026-10-18"
			tradeoff:   "この要求は主のノードが止まった場合。同期レプリケーション（REQ-0006）でも、複製先を2台以上にして「どれか1台に届けば成功」とするので、複製先が1台止まっても書き込みは続く。2台同時に止まった時は REQ-0039 のとおり決めた時間でエラーにする"
		}
	},
	{
		id:         "REQ-0013"
		title:      "etcd を使わない"
		statement:  "システムは、HA の構成要素として etcd を必要としてはならない"
		type:       "constraint"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0012"]
		stories:    ["US-003"]
		rationale: {
			why:        "etcd が新たな障害点になり、運用する部品が増えるため"
			source:     "作者の決定（2026-10-19）"
			decided_at: "2026-10-19"
			tradeoff:   ""
		}
		forbids: [
			{
				key:   "ha.dcs"
				value: "etcd"
			},
		]
	},
	{
		id:         "REQ-0014"
		title:      "Docker で HA 構成を起動できる"
		statement:  "利用者が配布の Docker 構成を起動した時、システムは3台（主1台と複製先2台）の HA 構成で動き始め、台数を増やせなければならない。同期の待ちを有効にして複製先が1台だけの設定で HA 構成を組もうとした時は、その設定をエラーで断り、3台以上が要ることをエラーメッセージで示さなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0012"]
		stories:    ["US-003"]
		rationale: {
			why:        "HA の構成を手作業で組まずに試せるようにするため"
			source:     "作者の決定（2026-10-18、2026-12-24）。一部は作者が任せた範囲で Claude が決めた"
			decided_at: "2026-12-24"
			tradeoff:   "優先度を should から must にしたのは、次以降と作らないもの以外の要件を全部最初のリリースに入れると作者が決めたため（2026-12-26）。HA 構成は合計3台から。2台を断るのは、2台では複製先が1台しかなく、その1台が止まると REQ-0039 のとおり書き込みがすべてエラーになり、HA のつもりで組んだのに止まりやすくなるべきではないため"
		}
	},
	{
		id:         "REQ-0015"
		title:      "構成ごとに TimescaleDB 同等以上の取り込み性能"
		statement:  "基準プロファイル（小: DB のメモリ 8GB、中: 16GB、大: 32GB）のいずれかで動かした時、システムは同じ機械の TimescaleDB と同等以上の取り込み性能を出し、その構成の目安の取り込み速度（小 約15万、中 約30万、大 約50万サンプル/秒）を満たさなければならない。HA 構成（REQ-0006 の複製先の受け取りを待つ）で使う時の比べ方は、どちらも3台の構成で、複製先に届くのを待つ同じ条件にする"
		type:       "quality"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0005"]
		stories:    ["US-006"]
		rationale: {
			why:        "低いリソースの環境でも、既存の代表的な時系列DBに見劣りしない規模で使えるようにするため"
			source:     "作者の決定（2026-10-19、2026-12-22、2026-12-24）。内訳や言い方の一部は Claude による"
			decided_at: "2026-12-24"
			tradeoff:   "同期レプリケーション（REQ-0006）の待ちを含めて満たせるかは、開発の最初の試作で見通しを確かめ、試験運用で測り直す。同じ条件で比べるのは、使う時と同じ条件で比べるべきため。届かない時は REQ-0006 を優先し、同期をやめずに、まず速くする工夫をして、それでも届かなければこの目標のほうを見直す。構成ごとの目安の速度は、1台の時の値。同期ありの3台では、同じ条件の TimescaleDB と同等以上かで見る。比べる TimescaleDB の設定（圧縮の有無、取り込みの経路）は、開発の最初の試作の始めに決める。各構成の目安は机上の概算（誤差2倍ほど）で確定値ではない。試験運用の実測で見直す"
		}
		measures: [
			{
				subject: "ingest.profile_small.samples_per_sec"
				op:      ">="
				value:   150000
				unit:    "samples/s"
			},
			{
				subject: "ingest.profile_medium.samples_per_sec"
				op:      ">="
				value:   300000
				unit:    "samples/s"
			},
			{
				subject: "ingest.profile_large.samples_per_sec"
				op:      ">="
				value:   500000
				unit:    "samples/s"
			},
		]
		terms: ["基準プロファイル", "サンプル"]
	},
	{
		id:         "REQ-0016"
		title:      "構成ごとの目安のアクティブ系列数まで扱える"
		statement:  "アクティブ系列がその基準プロファイルの目安（小 約200万、中 約500万、大 約1,000万）に達した時も、システムは取り込みと問い合わせを続けなければならない"
		type:       "quality"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0005"]
		stories:    ["US-006"]
		rationale: {
			why:        "TimescaleDB と同程度以上の規模を目標にしつつ、DB に使えるメモリに見合った規模を示すため"
			source:     "作者の決定（2026-10-19、2026-12-22）"
			decided_at: "2026-12-22"
			tradeoff:   "各構成の目安は机上の概算（誤差2倍ほど）で確定値ではない。試験運用の実測で見直す"
		}
		measures: [
			{
				subject: "ingest.profile_small.active_series"
				op:      ">="
				value:   2000000
				unit:    "series"
			},
			{
				subject: "ingest.profile_medium.active_series"
				op:      ">="
				value:   5000000
				unit:    "series"
			},
			{
				subject: "ingest.profile_large.active_series"
				op:      ">="
				value:   10000000
				unit:    "series"
			},
		]
		terms: ["アクティブ系列", "基準プロファイル"]
	},
	{
		id:        "REQ-0017"
		title:     "条件に合ったデータを指定の保存先へ移す"
		statement: "データが利用者の設定した配置の条件（経過日数とデータの種類の組み合わせ）を満たした時、システムはそのデータを条件に対応する保存先へ自動で移さなければならない"
		type:      "functional"
		status:    "draft"
		priority:  "must"
		stories:   ["US-002"]
		rationale: {
			why:                   "古いデータを高速な記憶装置に置き続けると、容量が足りなくなるため"
			source:                "作者の決定（2026-12-08、2026-12-21、2026-12-22、2026-12-23）"
			decided_at:            "2026-12-23"
			tradeoff:              "移す仕組み（PostgreSQL の標準の機能をどう使うか、定期実行の方法、移す間のロックの扱い）は未決"
			alternatives_rejected: ["インスタンスを新旧2つに分ける（2026-12 作者が却下）", "ZFS L2ARC や Thanos に任せる（2026-12 効果がないとして却下）"]
		}
		terms: ["世代", "保存先", "配置の条件", "データの種類"]
	},
	{
		id:         "REQ-0018"
		title:      "書き込みを抑える保存先へは、まとめてだけ書く"
		statement:  "利用者が2つ目以降の保存先に書き込みを抑える指定をした時、その保存先に対し、システムはサンプルの取り込みや、遅れて届いた値の受け付けでは書き込んではならず、それらの分はデータを移す処理（既定は1日1回、設定で変更可）の時に、それまでにたまった分をまとめて書かなければならない"
		type:       "quality"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0017"]
		stories:    ["US-002"]
		rationale: {
			why:        "HDD に常に書き込むと、ヘッドが動く音や消耗が続くため。書き込みをまとめれば、静かで遅い記憶装置にも古いデータを置けるため"
			source:     "作者の決定（2026-12-08、2026-12-21、2026-12-22、2026-12-23）"
			decided_at: "2026-12-23"
			tradeoff:   "1つ目の保存先（本体の置き場）は PostgreSQL の決まりで WAL・カタログ・一時ファイルとともに常に書かれるので、この指定はできない。HDD を静かにしたい時は、本体を速い装置に、HDD を2つ目以降に置く。取り込みと訂正以外の書き込み（移した後の周回防止の VACUUM やヒントビット、ノードを作り直して複製を取り直す時の丸ごとの書き込み）は、この要求の対象外とし、どれだけ起きるかを試験運用で測る"
		}
		terms: ["保存先"]
	},
	{
		id:         "REQ-0019"
		title:      "保存先や世代をまたいで1つの問い合わせで読める"
		statement:  "利用者が複数の保存先や世代にまたがる期間を問い合わせた時、システムはすべてのデータを1つの結果として返さなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0017"]
		stories:    ["US-002"]
		rationale: {
			why:        "置き場所や新旧で問い合わせ先が分かれると、時間軸をまたいだ比較がしづらいため"
			source:     "作者の決定（2026-12）"
			decided_at: "2026-12-21"
			tradeoff:   ""
		}
		terms: ["世代", "保存先"]
	},
	{
		id:        "REQ-0020"
		title:     "既定では生データを無期限に残す"
		statement: "保持期間を設定していない時、システムはサンプルを削除もダウンサンプリングもせず、生のまま残さなければならない"
		type:      "constraint"
		status:    "draft"
		priority:  "must"
		stories:   ["US-002"]
		rationale: {
			why:                   "古いデータも消さずに残し、過去と同じ粒度で比較できるべきため"
			source:                "作者の決定（2026-12-21）"
			decided_at:            "2026-12-21"
			alternatives_rejected: ["保持期間クラスで期限切れを消す（今は入れない）", "ダウンサンプリングで集計値だけ残す（今は入れない）"]
			tradeoff:              ""
		}
		asserts: [
			{
				key:   "retention.default"
				value: "unlimited"
			},
			{
				key:   "downsampling.default"
				value: "none"
			},
		]
	},
	{
		id:        "REQ-0021"
		title:     "古いほど高い圧縮率で持つ"
		statement: "データが古い世代へ移った時、システムは新しい世代より高い圧縮率で格納しなければならない"
		type:      "quality"
		status:    "draft"
		priority:  "must"
		stories:   ["US-002", "US-006"]
		rationale: {
			why:        "新しいデータは読む速さを、古いデータは容量の小ささを優先したいため"
			source:     "作者の決定（2026-10-19）"
			decided_at: "2026-10-19"
			tradeoff:   ""
		}
		terms: ["世代"]
	},
	{
		id:         "REQ-0022"
		title:      "圧縮や世代の切り替え時期を属性ごとに実行中に変えられる"
		statement:  "利用者が属性ごとの圧縮の対象期間を変更した時、システムは停止せずに次の処理からその期間を使わなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0021"]
		stories:    ["US-002", "US-004"]
		rationale: {
			why:        "圧縮に適した期間は格納するデータの性質によって違うため"
			source:     "作者の決定（2026-10-19）"
			decided_at: "2026-10-19"
			tradeoff:   ""
		}
	},
	{
		id:         "REQ-0023"
		title:      "圧縮済みの期間に遅れて届いた値を受け付ける"
		statement:  "圧縮済みの期間のサンプルが、受け付ける範囲（設定で変えられ、既定は7日前まで）の中で遅れて届いた時、システムはそれを受け付け、書き込みを抑える保存先への移動を待たずに、以後の問い合わせに反映しなければならない（読み出しを分けた別のノードでいつ見えるかは、REQ-0025 の Pgpool-II の振る舞いに従う）。受け付ける範囲より古い値が混ざって届いた時は、範囲内の値を保存し、範囲外の値だけを捨てて、捨てた数を REQ-0041 の値として数えなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0018", "REQ-0021"]
		stories:    ["US-001", "US-004"]
		rationale: {
			why:        "圧縮済みのデータを更新できないことが TimescaleDB の課題で、同じ問題を繰り返さないため"
			source:     "作者の決定（2026-10-19、2026-12-23、2026-12-24）。一部は作者が任せた範囲で Claude が決めた"
			decided_at: "2026-12-24"
			tradeoff:   "書き込みを抑える保存先にある分は REQ-0018 に従い移動の時まで書かないので、それまでの遅れて届いた値の置き場所と読み出し時の合わせ方は設計（実装PRに書く）。読み出しを Pgpool-II で別のノードへ分ける場合（REQ-0025）、複製が届くまでの間は古い値が返りうる。書いた直後の別のノードでの見え方は Pgpool-II の動きに任せ、DB 側で独自の仕組みや保証は作らない。遅れの上限は Pgpool-II の設定として運用で決める。保存済みの値の上書きは REQ-0036 で次以降のリリースに回す。範囲内の値まで欠かすべきではないので、まとめては断らず、範囲外の値だけを捨てる。送信元への応答の種類（成功にするか、一部を受け付けなかったと知らせるか）は設計で決める。「7日前まで」の基準（受け取った時刻か、系列の最新の値か）と、未来の時刻の値の扱いは設計で決める。受け付けなかった値は数で分かるようにする（REQ-0041）"
		}
	},
	{
		id:        "REQ-0024"
		title:     "長期運用でパーティションの総数を抑える"
		statement: "10年運用した時も、システムはパーティションの総数を上限以内に保たなければならない"
		type:      "quality"
		status:    "draft"
		priority:  "must"
		stories:   ["US-002", "US-006"]
		rationale: {
			why:        "パーティションが増え続けると、問い合わせの計画とメモリの負担が増えて性能が落ちるため"
			source:     "作者の決定（2026-10-19）"
			decided_at: "2026-10-19"
			tradeoff:   "上限の値は未定。PostgreSQL 公式の目安は数千まで"
		}
	},
	{
		id:         "REQ-0025"
		title:      "アクセスを Pgpool-II 経由で分散する"
		statement:  "クライアント（Prometheus、Grafana、一般のアプリ）が接続した時、システムはその接続を、取り込みの書き込みも含めて Pgpool-II 経由で受け、読み出しを各ノードへ分散しなければならない"
		type:       "constraint"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0012"]
		stories:    ["US-003"]
		rationale: {
			why:        "既存の Pgpool-II を使って、読み出しの負荷を複数のノードへ分けるため"
			source:     "作者の決定（2026-10-18、2026-10-19、2026-12-23）"
			decided_at: "2026-12-23"
			tradeoff:   "優先度を should から must にしたのは、次以降と作らないもの以外の要件を全部最初のリリースに入れると作者が決めたため（2026-12-26）。書き込みまで Pgpool-II 経由にすると取り込み性能（REQ-0015）を落とすおそれがある。Pgpool-II 経由の書き込みの公式の性能値は無く、試験運用で測る。REQ-0015 に届かなければ書き込みだけ直結に変え、この要求を書き換える。その時は、主のノードが替わったときに古い主へ書かない備えが要る。書いた直後に別のノードで古い値が返りうることは Pgpool-II の仕様どおりとし、DB 側で独自の保証は作らない（遅れの上限は Pgpool-II の設定として運用で決める）。未確認: REQ-0033 の「DB だけの応答」と REQ-0015 の比べ方に、Pgpool-II の中継の分を含めるか"
		}
	},
	{
		id:        "REQ-0026"
		title:     "サーバー1台でも保存先を分けられる"
		statement: "PostgreSQL のサーバーが1台だけの時も、記憶装置が2つ以上つながっていれば、システムは保存先を分けて、配置の条件・移動・書き込みを抑える指定を含む機能を動かさなければならない（記憶装置が1つだけの時は保存先が1つ目だけになり、取り込み・圧縮・問い合わせは動くが、移動と書き込みを抑える指定は使えない）"
		type:      "constraint"
		status:    "draft"
		priority:  "must"
		stories:   ["US-002", "US-006"]
		rationale: {
			why:        "HA 構成にしないサーバー1台の環境でも、記憶装置の速さや用途に合わせてデータの置き場所を変えられるようにするため"
			source:     "作者の決定（2026-12-22、2026-12-23）"
			decided_at: "2026-12-23"
			tradeoff:   "記憶装置が1つだけの時は、1つ目の保存先だけで動かす。同じ記憶装置の中に2つ目以降の保存先を作る設定は、REQ-0035 によりエラーで断る。サーバーが2台以上の HA 構成でも、保存先の分け方は同じ（同じパスの置き場は REQ-0034）"
		}
		terms: ["保存先", "配置の条件", "サーバー", "記憶装置"]
	},
	{
		id:         "REQ-0027"
		title:      "最初のリリースはメトリクスを扱う"
		statement:  "最初のリリースで、システムはデータの種類としてメトリクスを保存・配置・問い合わせできなければならない"
		type:       "constraint"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0005", "REQ-0017"]
		stories:    ["US-001"]
		rationale: {
			why:        "最初に使う用途が Prometheus のメトリクスで、まずそれを確実に動かすため"
			source:     "作者の決定（2026-12-22）"
			decided_at: "2026-12-22"
			tradeoff:   ""
		}
		terms: ["データの種類"]
	},
	{
		id:         "REQ-0028"
		title:      "データの種類を後から足せる"
		statement:  "新しいデータの種類（例: ログ）を追加する時、システムは既存の種類の保存・配置・問い合わせを作り直さずに、その種類を加えられなければならない"
		type:       "quality"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0017", "REQ-0027"]
		stories:    ["US-002", "US-004"]
		rationale: {
			why:        "ログのようなデータは必要になった時点で加えたく、そのたびに作り直さずに済むようにするため"
			source:     "作者の決定（2026-12-22）"
			decided_at: "2026-12-22"
			tradeoff:   ""
		}
		terms: ["データの種類"]
	},
	{
		id:         "REQ-0029"
		title:      "ログの保存は最初のリリースでは作らない"
		statement:  "システムは、ログのデータを保存・検索できなければならない（MoSCoW の wont: 最初のリリースでは作らず、次以降のリリースで必要になったら加える）"
		type:       "functional"
		status:     "draft"
		priority:   "wont"
		depends_on: ["REQ-0028"]
		stories:    ["US-004"]
		rationale: {
			why:        "ログを入れると検索などの作る範囲が大きく広がり、メトリクスの最初のリリースが遅れるため"
			source:     "作者の決定（2026-12-22）"
			decided_at: "2026-12-22"
			tradeoff:   ""
		}
		terms: ["データの種類"]
	},
	{
		id:        "REQ-0030"
		title:     "DB は保存と問い合わせの機能だけを持つ"
		statement: "システムは、時系列データの保存と問い合わせのデータベース機能と、その汎用の出入り口（Prometheus の remote write・remote read・PromQL）だけを提供し、特定の用途のデータを取り込む機能と表示する機能を持ってはならない"
		type:      "constraint"
		status:    "draft"
		priority:  "must"
		stories:   ["US-004"]
		rationale: {
			why:        "データの取り込みや表示は使う側のアプリや道具が受け持ち、DB 本体は保存の基盤に専念するため"
			decided_at: "2026-12-22"
			source:     "作者の決定（2026-12-22）"
			tradeoff:   "Prometheus 向けの出入り口は特定の用途ではなく汎用の口として持つ（REQ-0031、切り離せる作り）。DB 自身の状態の値を SQL で読めるようにすること（REQ-0041）は DB の機能の中、保守用の CLI ツール（REQ-0042）は DB 本体の外にあるので、どちらもこの要求と両立する（Claude の読み）。OpenTelemetry の受け口（OTLP）を足さないのは REQ-0045"
		}
		forbids: [
			{
				key:   "scope.data_specific_ingest"
				value: "included"
			},
			{
				key:   "scope.visualization"
				value: "included"
			},
		]
	},
	{
		id:         "REQ-0031"
		title:      "Prometheus 向けの機能を切り離せる"
		statement:  "システムは、Prometheus 向けの機能（remote write・remote read・PromQL・HA ペアの重複排除）を本体と一緒に配り、本体を作り直さずに別の部品として切り離して動かせる構成でなければならない"
		type:       "quality"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0005", "REQ-0030"]
		stories:    ["US-001"]
		rationale: {
			why:        "最初は動かす部品を1つにして運用を軽くしつつ、DB 本体を保存の基盤に絞りたくなった時に別の部品へ分けられるようにするため"
			source:     "作者の決定（2026-12-22）"
			decided_at: "2026-12-22"
			tradeoff:   ""
		}
	},
	{
		id:         "REQ-0032"
		title:      "構成を選ぶと既定値がそろう"
		statement:  "利用者が基準プロファイル（小・中・大）を選んだ時、システムは区画の幅と raw を持つ時間をその構成の既定値にし、利用者が個別に変えた値はそのまま使わなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0015", "REQ-0016"]
		stories:    ["US-006"]
		rationale: {
			why:        "DB に使えるメモリに合った値を利用者が一つずつ調べずに済み、8GB の環境でも取り込みが遅くならないようにするため"
			source:     "作者の決定（2026-12-22）"
			decided_at: "2026-12-22"
			tradeoff:   "既定値そのものは机上の概算から置き、試験運用の実測で見直す"
		}
		terms: ["基準プロファイル"]
	},
	{
		id:         "REQ-0033"
		title:      "直近1時間の範囲クエリを今の環境と同等以上の速さで返す"
		statement:  "直近1時間の範囲クエリを受けた時、システムは対象が24系列までのものを0.03秒以内、25系列から216系列までのものを0.1秒以内に返さなければならない（どちらも、今と同じデータ量のもとで、DB の応答時間の中央値で見る）"
		type:       "quality"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0007", "REQ-0032"]
		stories:    ["US-001", "US-006"]
		rationale: {
			why:        "置き換える前の時系列DBより読み出しが遅くなると、ダッシュボードの使い勝手が落ちるため"
			source:     "作者の決定（2026-12-22、2026-12-23）。内訳や言い方の一部は Claude による"
			decided_at: "2026-12-22"
			tradeoff:   "比べる基準は、取り込み（REQ-0015）は TimescaleDB、読み出しは置き換える前の時系列DB。試験運用で測り、どうしても厳しければ見直す。測り方: 中央値で見る、DB だけの応答（表示の道具は REQ-0030 で範囲外）、置き換える前と同じデータ量。PromQL 経由で測ることと小構成で測ることは Claude の案。95%点で見る案もあったが、中央値で見ることにした。未確認: 取り込みの負荷がかかった状態で測るか、216系列を超えるものの目標。SQL 経由も対象にするなら REQ-0010 にもつながる"
		}
		measures: [
			{
				subject: "query.recent_1h.series_1_to_24.latency_p50"
				op:      "<="
				value:   0.03
				unit:    "s"
			},
			{
				subject: "query.recent_1h.series_25_to_216.latency_p50"
				op:      "<="
				value:   0.1
				unit:    "s"
			},
		]
		terms: ["系列", "範囲クエリ"]
	},
	{
		id:         "REQ-0034"
		title:      "同じ置き場が無いノードがあれば、保存先の追加を断る"
		statement:  "利用者が2つ目以降の保存先を足そうとした時、どれかのノードに同じパスの置き場が無ければ、システムはその追加を断らなければならない"
		type:       "constraint"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0012", "REQ-0014", "REQ-0017"]
		stories:    ["US-002", "US-003"]
		rationale: {
			why:        "複製先のノードに同じ置き場が無いと複製が止まり、ノード障害への備え（REQ-0012）が気づかないうちに失われ、同期レプリケーション（REQ-0006）では書き込みも止まりうるため"
			source:     "作者の決定（2026-12-23）。内訳や言い方の一部は Claude による"
			decided_at: "2026-12-23"
			tradeoff:   "PostgreSQL では、テーブルスペースのパスが複製先のノードでもそのまま使われる（装置まで同じである必要はない）。配布の Docker の HA 構成（REQ-0014）は、全ノードで同じパスに記憶装置をつなぐ形にする。2つ目以降の保存先の装置が壊れると、そのノードは起動できなくなりうる"
		}
		terms: ["保存先"]
	},
	{
		id:         "REQ-0035"
		title:      "保存先どうしが同じ記憶装置を指していたら、設定をエラーで断る"
		statement:  "利用者が保存先を2つ以上設定した時、それらが同じ記憶装置を指していれば、システムはその設定をエラーで断り、断った理由と利用者が何をすればよいかをエラーメッセージで示さなければならない。同じ記憶装置かどうかを見分けられない時は、設定を断らずに、見分けられなかったことを警告で示さなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0017", "REQ-0018"]
		stories:    ["US-002"]
		rationale: {
			why:        "保存先を分けたつもりで同じ記憶装置に書き続け、分けた狙い（書き込みを減らす、容量を分ける）が効いていないことに気づけないままになるべきではないため"
			source:     "作者の決定（2026-12-23、2026-12-24）。一部は作者が任せた範囲で Claude が決めた"
			decided_at: "2026-12-24"
			tradeoff:   "優先度を should から must にしたのは、次以降と作らないもの以外の要件を全部最初のリリースに入れると作者が決めたため（2026-12-26）。HDD かどうかで判断しないのは、HDD かどうかは判定できない見込みのため。警告だけにする案（1つの記憶装置の中で保存先を分けて試せるが書き込みは減らない）は選ばなかった。メッセージで示す「何をすればよいか」の例は、別の装置を指定する、保存先を1つ目だけにする。書き込みを抑える保存先を DB がいつも書く置き場に設定する場合の確かめは足さず、その設定をすると書き込みが減らないことは説明に注意として書く。区画・LVM・RAID・ZFS・仮想ディスク・コンテナの中・ネットワーク越しの記憶装置などで「同じ装置」を正しく見分けられるかは未確認。見分けられない時に警告だけにするのは、配布の Docker 構成（REQ-0014）のように中から装置が見えない環境で、DB を動かせなくなるべきではないため"
		}
		terms: ["保存先", "記憶装置"]
	},
	{
		id:         "REQ-0036"
		title:      "保存済みの値の上書きは次以降のリリースで作る"
		statement:  "システムは、保存済みの値を、後から届いた値で上書きできなければならない（MoSCoW の wont: 最初のリリースでは作らず、次以降のリリースで作る）"
		type:       "functional"
		status:     "draft"
		priority:   "wont"
		depends_on: ["REQ-0023"]
		stories:    ["US-001", "US-004"]
		rationale: {
			why:        "Prometheus から届くのは主に遅れた値で、上書きは最初のリリースに要らないため"
			source:     "作者の決定（2026-10-19、2026-12-23）"
			decided_at: "2026-12-23"
			tradeoff:   "理由の言い方は Claude。最初のリリースで、同じ系列・同じ時刻で値が違うものが届いた時は REQ-0040 のとおり先に届いた方を残す"
		}
	},
	{
		id:         "REQ-0037"
		title:      "空きが少なくなったら、新しい書き込みをエラーで断る"
		statement:  "1つ目の保存先の空きが決めた境目（設定で変えられる）より少なくなった時、システムは満杯になる前に新しい書き込みを、送信元が後で送り直す種類のエラーで断り、古いデータを自動で消さずに読み出しを続け、書き込みを断っていることを REQ-0041 の値として出さなければならない。2つ目以降の保存先だけ空きが少なくなった時は、書き込みは断らずに、その保存先への移動を止めなければならない。断っている間も、空きを戻すための圧縮と、データを消す操作（削除や保持期間の設定）は受け付けなければならない。2つ目以降の保存先への移動を止めていることも REQ-0041 の値として出さなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0020"]
		stories:    ["US-002", "US-003"]
		rationale: {
			why:        "満杯になって DB が壊れたり止まったりするのを防ぎ、断っていることに監視で気づけるようにするため"
			source:     "作者の決定（2026-12-23、2026-12-24）。一部は作者が任せた範囲で Claude が決めた"
			decided_at: "2026-12-24"
			tradeoff:   "境目の最初の値は、空きが5%を切った時（Claude の案で、根拠は無い。試験運用で見直す）。送り直す種類のエラーにするのは、断っている間のデータを欠かすべきではないため（Prometheus は 5xx と設定によっては 429 を送り直し、ほかの 4xx はその分を捨てる。REQ-0038・0039 も同じ種類にし、番号は設計で実装PRに書く）。送り直しは Prometheus の手元に残っている間だけ効くので、長く断り続けるとその先は欠ける。複製先は REQ-0006 のとおりどれか1台に届けばよいので、1台だけ空きが少なくなっても書き込みは続き、全部が受け取れなくなれば REQ-0039 のとおりエラーになる（この場合のための仕組みは足さない）。圧縮は一時的に空きを使うので、境目には圧縮1回分の余りを見込む（設計）。通知や表示は監視の道具の側で、システムは値を読める形で出すところまで（REQ-0030 と両立）。この DB 自身に監視データを書いている構成では、断っている間は監視データも書けない。値は SQL で読めるので、外の道具からは読める（REQ-0041）"
		}
	},
	{
		id:         "REQ-0038"
		title:      "主を替える時は、最新のデータを受け取り済みの複製先を選ぶ"
		statement:  "主のサーバーが止まって別のサーバーを新しい主にする時、システムは最新のデータを受け取り済みの複製先を新しい主に選ばなければならない。応答する複製先だけでは最新のデータを受け取り済みだと確かめられない時（複製先が1台でも応答しない時）は、自動では切り替えずに書き込みを止めて待ち、止まっていることを REQ-0041 の値として出さなければならない。利用者の操作があれば、直前のデータを失うのを承知の上で古い複製先を新しい主にできなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0006", "REQ-0012", "REQ-0014", "REQ-0041"]
		stories:    ["US-003"]
		rationale: {
			why:        "複製先は「どれか1台に届けば成功」なので、受け取っていない複製先を新しい主にすると、成功を返したデータを失うため。保存したと確かめて成功を返したデータを、知らないうちに失うべきではないため。急ぐ時に利用者が承知の上で選べる道は残すべきため"
			source:     "作者の決定（2026-12-23、2026-12-24）。内訳や言い方の一部は Claude による"
			decided_at: "2026-12-24"
			tradeoff:   "めったに起きない場合なので、この場合のための専用の仕組みは作り込まない。Pgpool-II では、新しい主を選んで昇格させる処理（failover_command）を利用者が用意する。この選び方の処理はシステムが用意し、配布の HA 構成（REQ-0014）に含める。利用者が自分で Pgpool-II を組む場合は、その処理を使うよう説明に書き、使わない構成ではこの要求を守れない。選び方の処理を拡張の中に置くか、Pgpool-II に渡す台本として配るかは設計（実装PRに書く）。書き込みを止めて待つ間、送信元には REQ-0039 と同じく送り直せる種類のエラーを返す。主が止まった後は、止まっている複製先が受け取り済みだったかを確かめられないので、主と複製先1台が同時に止まると、残った1台が実は最新でも止めて待つことになる（簡単に保つための割り切り）。値の出し方は REQ-0041"
		}
		terms: ["サーバー"]
	},
	{
		id:         "REQ-0039"
		title:      "複製先が全部止まったら、決めた時間でエラーを返す"
		statement:  "HA 構成で remote write か SQL の書き込みを受け付けた時、決めた時間のうちに複製先のどれか1台が保存したことを確かめられなければ、システムは送信元に、後で送り直せる種類のエラー（REQ-0037 と同じ種類）を返さなければならない。圧縮や移動のようなシステムの中の書き込みは、エラーにせずに待ち、確かめられるようになってからやり直さなければならない。待つ時間は設定で変えられなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0006", "REQ-0014"]
		stories:    ["US-001", "US-003"]
		rationale: {
			why:        "1台にしかないデータを「保存できた」と伝えるべきではなく、返事をしないまま送信元を待たせ続けるべきでもないため。送り直してもらえば、複製先が戻った後にデータを欠かさずに済む"
			source:     "作者の決定（2026-12-24）。内訳や言い方の一部は Claude による"
			decided_at: "2026-12-24"
			tradeoff:   "待つ時間の最初の値は未決（Claude の案は10秒）。Prometheus の remote write の時間切れ（remote_timeout）は既定で30秒。それより短くして、時間切れではなくこちらのエラーとして返す（どちらでも Prometheus は送り直すが、こちらのエラーなら理由が DB 自身の値に残る）。エラーを返した時点で主には書けているので、送り直しで同じデータが2度届く（REQ-0040 のとおり1つにまとめる）。エラーの番号（HTTP の状態コード）は REQ-0037 と同じく設計で実装PRに書く。この状態は REQ-0041 の値として出す。1台だけで動かす時は複製先が無いので、この要求は当てはまらない"
		}
		terms: ["サーバー"]
	},
	{
		id:         "REQ-0040"
		title:      "同じ系列の同じ時刻に2度届いた値は1つにする"
		statement:  "同じ系列の同じ時刻のサンプルが、すでに保存されているのにもう一度届いた時、システムは値が同じなら1つにまとめ、値が違うなら先に保存した値を残して後から届いた値を捨て、捨てた数を REQ-0041 の値として数えなければならない。HA 構成では、どちらの場合も、すでにある値が複製先のどれか1台に保存されたと確かめるまでは、送信元に成功を返してはならない（1台だけで動かす時は、すでにある値がそのノードで永続化されていると確かめてから返す）"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0006", "REQ-0023", "REQ-0039"]
		stories:    ["US-001"]
		rationale: {
			why:        "送り直し（REQ-0039）で同じデータが2度届くのは普通に起きることなので、保存量も集計も二重になるべきではないため。重複と分かった分でも、1台にしかないデータを「保存できた」と伝えるべきではないため（REQ-0039 と同じ考え）。値が違う時に後の値で上書きするのは REQ-0036 で次以降のリリースに回したので、最初のリリースでは保存済みの値を黙って変えるべきではなく、捨てたことは数で分かるべきため"
			source:     "作者が任せた範囲で Claude が決めた（2026-12-24）"
			decided_at: "2026-12-24"
			tradeoff:   "捨てた値も、送信元には成功として返る（送り直してもらっても同じことになるので）。上書きを作る時（REQ-0036）にこの扱いは見直す。1台だけで動かす時は複製先が無いので、複製先の確かめは当てはまらない"
		}
	},
	{
		id:         "REQ-0041"
		title:      "DB 自身の状態を SQL で読める値として出す"
		statement:  "システムは、自身の状態として、少なくとも、書き込みを断っていること（REQ-0037）、主を切り替えずに書き込みを止めていること（REQ-0038）、複製先の確かめを待ち切れずにエラーを返していること（REQ-0039）、2つ目以降の保存先への移動を止めていること（REQ-0037）、捨てた値の数（REQ-0023・0040）を SQL で読める値として出し、配布の Docker 構成（REQ-0014）では Prometheus から集められるようにしなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0030"]
		stories:    ["US-002", "US-003"]
		rationale: {
			why:        "利用者は、DB が書き込みを断っている時や値を捨てている時に、監視で気づけるべきため。DB 本体は保存と問い合わせに専念する（REQ-0030）ので、値は DB の機能である SQL で読める形で出し、集めて表示するのは外の道具に任せるべきため"
			source:     "作者の決定（2026-12-23、2026-12-24）。一部は作者が任せた範囲で Claude が決めた"
			decided_at: "2026-12-24"
			tradeoff:   "Prometheus から集めるには、SQL を読んで Prometheus の形にする道具（postgres_exporter など）を使う想定（Claude の読み。配布の Docker 構成に含めるかは設計）。値の名前と一覧は設計で実装PRに書く。DB の外に /metrics のような口を別に持つのは、REQ-0030 の出入り口を増やすので今は作らない"
		}
	},
	{
		id:         "REQ-0042"
		title:      "バックアップと復元を、別のメンテナンス用 CLI ツールで行える"
		statement:  "システムは、バックアップと復元を DB 本体の機能ではなく、別のメンテナンス用の CLI ツールとして提供しなければならない。利用者がそのツールでバックアップを取った時は、すべての保存先（1つ目と2つ目以降）のデータを含めて取り、そのバックアップから前の状態へ戻せなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0017", "REQ-0030"]
		stories:    ["US-002", "US-003"]
		rationale: {
			why:        "3台に複製していても、間違えて消したデータは3台とも消えるので、複製とは別に前の状態へ戻せるべきため。保守の作業は DB 本体の機能と分け、別のツールとして切り出されているべきため"
			source:     "作者の決定（2026-12-24）。内訳や言い方の一部は Claude による"
			decided_at: "2026-12-24"
			tradeoff:   "CLI ツールは DB 本体の外にあるので、DB 本体を保存と問い合わせに絞る REQ-0030 と両立する（Claude の読み）。中で PostgreSQL の標準の仕組み（pg_basebackup や WAL の保管）を使うかは設計で決める。HA 構成（3台）へどう戻すか（主に戻して複製先を作り直すなど）も設計。手で古い複製先に切り替える操作（REQ-0038）など、ほかの保守の操作も同じ CLI に置くかは未決（Claude の設計の候補としては、同じ CLI にまとめると保守の入口が1つになる）"
		}
		terms: ["保存先"]
	},
	{
		id:         "REQ-0043"
		title:      "止まった系列の値を出し続けず、メトリクスの説明と単位を残す"
		statement:  "Prometheus から系列が古くなった印（staleness marker）が届いた時、システムはPromQL でその印の時刻より後の時刻を評価する時、その系列の古い値を返してはならない。メトリクスの説明・種類・単位（メタデータ）が届いた時は、それを保存し、問い合わせで返さなければならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0005", "REQ-0007"]
		stories:    ["US-001"]
		rationale: {
			why:        "最初のリリースで、普通のメトリクスを正しく保存して読めるべきため。止まった監視対象の値が出続けると、止まったことに気づけないため。説明と単位が無いと、Grafana などで値の意味が分からないため"
			source:     "作者の決定（2026-10-18、2026-12-24）。内訳や言い方の一部は Claude による"
			decided_at: "2026-12-24"
			tradeoff:   "最初のリリースに入れる。受ける remote write の形式（1.0 か 2.0 か）は設計で決め、どちらでも説明・種類・単位を返す（1.0 ではメタデータはメトリクス名ごとに別便で届く）。SQL で読む時に印がどう見えるかは設計。メタデータを返す口（Prometheus の metadata API にあたるもの）をどこに置くかは設計（REQ-0031 の切り離せる部品の中に置く想定、Claude の読み）"
		}
	},
	{
		id:         "REQ-0044"
		title:      "exemplar と新しい形式のヒストグラムは次以降のリリースで作る"
		statement:  "システムは、Prometheus から届く exemplar（トレースへの目印）と、新しい形式のヒストグラム（native histogram）を保存し、問い合わせで返せなければならない（MoSCoW の wont: 最初のリリースでは作らず、次以降のリリースで作る）"
		type:       "functional"
		status:     "draft"
		priority:   "wont"
		depends_on: ["REQ-0005", "REQ-0007"]
		stories:    ["US-001"]
		rationale: {
			why:        "最初のリリースでは、今使っている監視の見え方がそのまま動くことを優先すべきため"
			source:     "作者の決定（2026-12-24）。内訳や言い方の一部は Claude による"
			decided_at: "2026-12-24"
			tradeoff:   "exemplar は Promscale にあった機能で（未確認）、Promscale の機能を引き継ぐうちこの部分は後に回す。新しい形式のヒストグラムは Promscale の開発終了までに入っていない（未確認）。どちらも Prometheus 側で送る設定（send_exemplars、send_native_histograms）を有効にしないと送られないので、後に回しても普通の監視は変わらない。最初のリリースでこれらが届いた時の扱い（捨てて数えるなど）は設計で決める"
		}
	},
	{
		id:         "REQ-0045"
		title:      "OpenTelemetry はメトリクスだけを、Prometheus の形に変えて受ける"
		statement:  "OpenTelemetry のメトリクスが Prometheus の形に変えられ、remote write で届いた時（OpenTelemetry Collector から直接でも、vmagent のように集めて送る道具を通してでも）、システムはそれをほかのメトリクスと同じく保存し、問い合わせで返さなければならない。最初のリリースでは、システムは OpenTelemetry の受け口（OTLP）を持ってはならない"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0005", "REQ-0029", "REQ-0030"]
		stories:    ["US-001"]
		rationale: {
			why:        "DB 本体は保存と問い合わせの汎用の口だけを持つべきで（REQ-0030）、OpenTelemetry の形からの変換は、それを受け持つ Collector に任せるべきため。OpenTelemetry で集めたメトリクスも、普通のメトリクスの範囲（REQ-0043）で欠かさずに保存できるべきため。ログは最初のリリースの範囲を広げるべきではなく（REQ-0029）、トレースは使う場面が無いうちは受け口を増やすべきではないため"
			source:     "作者の決定（2026-12-24、2026-12-25）。内訳や言い方の一部は Claude による"
			decided_at: "2026-12-25"
			tradeoff:   "ログの保存は REQ-0029 のとおり次以降のリリース。次以降のリリースでも OTLP を持たないかは未定、トレースを受けるかも未定。Collector から直接送る形（prometheusremotewrite）は、累積でない（delta の）カウンターなどを捨てるので、累積で送るか Collector で累積に直す必要がある（prometheus exporter を集めて送る形なら累積に直る）。OpenTelemetry の exponential histogram は新しい形式のヒストグラムになるので、exemplar と同じく REQ-0044 で次以降のリリース。名前は Collector の既定の変換（下線への置き換えと _total や単位の接尾辞、リソースの属性は target_info）を前提にし、点を含む UTF-8 の名前を受けるかは設計で決める"
		}
	},
	{
		id:         "REQ-0046"
		title:      "開発用に、1台で動く Docker の構成も配る"
		statement:  "利用者が開発用の Docker 構成を起動した時、システムは PostgreSQL のサーバー1台で、HA 構成と同じ機能（保存先の分け方を含む）を動かし始めなければならない（1台の時は REQ-0006 のとおり複製を待たずに保存し、そのサーバーが止まると書き込みも止まる）"
		type:       "functional"
		status:     "draft"
		priority:   "must"
		depends_on: ["REQ-0006", "REQ-0014", "REQ-0026"]
		stories:    ["US-003", "US-005"]
		rationale: {
			why:        "本番は3台で動かしても、開発や試す時は手元で1台ですぐに立ち上げられるべきため。1台の構成を利用者が自分で組むと、配布の3台の構成と設定がずれ、試した結果が本番と食い違うべきではないため"
			source:     "作者の決定（2026-12-26）。内訳や言い方の一部は Claude による"
			decided_at: "2026-12-26"
			tradeoff:   "2台の HA 構成を断る REQ-0014 はそのまま。1台の構成は HA ではないので、主の切り替え（REQ-0012・0038）と複製先の待ち（REQ-0039）は当てはまらない。3台の構成とどこまで同じ設定を共有するかは設計（実装PRに書く）"
		}
		terms: ["サーバー", "保存先"]
	},
]
