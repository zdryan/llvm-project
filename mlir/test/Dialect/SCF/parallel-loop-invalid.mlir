// RUN: not mlir-opt %s -pass-pipeline='builtin.module(func.func(scf-parallel-loop-tiling{parallel-loop-tile-sizes=0,0}))' 2>&1 | FileCheck %s

// The error is reported at an unknown location because it is caused by an
// invalid pass option.
// CHECK: error: tile size cannot be 0

func.func @parallel_loop(%arg0 : index, %arg1 : index, %arg2 : index) {
  scf.parallel (%i) = (%arg0) to (%arg1) step (%arg2) {}
  return
}
