

1. Install Quartus Prime Lite Edition
1. Get License for Altera FPGA Starter Edition
1.


## References
- Batch script for ModelSim
https://www.paltek.co.jp/techblog/techinfo/210305_02

- Get license for Questa - Altera FPGA starter edition
https://www.macnica.co.jp/business/semiconductor/articles/altera/139706/

## Cautions
- Altera FPGA Starter Editionではprogram使えないっぽい
実行時にライセンスのエラーではじかれる

- 構造体の配列
combinationとffが混じってると実行時にエラーが出る。
Port接続が混じっててもエラー。



## 重い処理の所要時間

- load_ppm実行時間
+ class: 8.77sec（648x488, 100回平均）
+ DPI-C: 0.173sec（648x488, 1000回平均）

- save_ppm実行時間
+ class: 0.76sec （648x488, 100回平均）
+ DPI-C: 0.113sec（648x488, 1000回平均）
