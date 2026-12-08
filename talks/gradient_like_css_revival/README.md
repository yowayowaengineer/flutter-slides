# gradient_like_css_revival

岡山.Flutter（2026-12-12, 20 分枠）の登壇資料。

放置していた自作パッケージ [gradient_like_css](https://pub.dev/packages/gradient_like_css) に、
まだ使ってくれている人がいると気づき、Claude Duet と一緒に 1.1.0 → 2.0.0 まで一気に出した話。

- デッキ内のグラデーションは、gradient_like_css 2.0.0 に CSS の文字列を渡して描いている
- 「CSS を貼るとその通りに描かれる」実演スライド（`/demo`）がある。プリセットのボタンでも操作できる
- 文字入力中は ← → がカーソル移動になる。Esc か Enter で入力を抜けてから次のスライドへ

```bash
cd talks/gradient_like_css_revival
fvm flutter run -d chrome
```
