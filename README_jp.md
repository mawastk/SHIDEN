![Logo](https://github.com/mawastk/SHIDEN/blob/main/SHIDEN.png?raw=true)

# SHIDEN
GDScriptで作成されたSmash Hit用メッシュベイカー

![Screenshot](https://github.com/mawastk/SHIDEN/blob/main/SC1.png?raw=true)

# 使い方
申し訳ございませんが、現時点ではかなり品質が低いため、使用するのは難しい状態です<br>
Hyperspaceと連携して動作することを想定して開発されています<br>

使用することは不可能ではありませんが、推奨はいたしません

# 進捗
メッシュファイルを扱い始めてから２～３年、ついに動作するメッシュを作成することに成功しました！
しかし、アンビエントオクルージョン、タイルの回転、タイルの端数処理はまだ不完全なので、今後作成する予定です

# Hyperspaceとの連携
現在のHyperspaceではEditor、Exporter、Testerの３つに分かれて動作していますが、Exporterが互換性の問題を引き起こしやすいため、Editorにメッシュベイカーを組み込むことにしました<br>

メッシュベイカーは複雑な仕組みを持つので、Hyperspaceに実装するより先にSHIDENとして完成させることを目標にしています

![Screenshot](https://github.com/mawastk/SHIDEN/blob/main/SC2.png?raw=true)

↑ SHIDENでベイクしたチェックポイント7

# どうしても使用したい場合
ソースのshidenフォルダを使いたいプロジェクトにコピーしてください、その後はShidenクラスを使用可能になります。<br>
Shidenをインスタンス化した後、_bake()関数を使用してください<br>
_bake(セグメントxml : String, エクスポートのパス（仮）：String, テンプレートjson：String)<br>
テンプレートjsonはHyperspaceで内部的に使用されている仕組みですが、不便なため消去する予定です<br>

パスの引数が存在するにもかかわらず、最終的なデータを返り値で返してしまうミスが発生しています、今後のアップデートで修正いたします
