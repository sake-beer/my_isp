

1. Install Vivado standard edition
C:\Xilinx\2025.1
1. Add path
C:\Xilinx\2025.1\Vivado\.settings64-Vivado.bat

1. Get License for Altera FPGA Starter Edition


## References

https://qiita.com/vega77/items/be284e1fc955381d0dae

## Cautions
- non-voidなpure DPI関数はNG
何か返すようにすれば回避できる

- output/inputの引数がpure DPI関数で使えない
contextにすればいい

## 重い処理の所要時間

- load_ppm実行時間
+ class: 8.77sec（648x488, 100回平均）
+ DPI-C: 0.173sec（648x488, 1000回平均）

- save_ppm実行時間
+ class: 0.76sec （648x488, 100回平均）
+ DPI-C: 0.113sec（648x488, 1000回平均）
