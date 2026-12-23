## Asynchronous FIFO

* Depth = 8 words stored
* Word width is parameterized
* Inputs: data_in, write and read clock/reset/enable
* Outputs: data_out, full flag, empty flag 

**Notable details**
* Two synchronizer flops on each side 
* Flags are registered
    * Computed using the gray-encoded next read/write pointers
* Read/write gray-encoded pointers are registered
    * Gray-encoding is a series of XOR operations with associated time to settle
    * When opposite side's first synchronizer flop samples the gray code, it may not be fully settled
    * Register the gray code read/write pointers on same-side clock to ensure synchronizer flop always samples valid gray code
    * Tradeoff is latency but stale pointers are accepted as a core principle in this design

