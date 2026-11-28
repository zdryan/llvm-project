// RUN: mlir-opt %s -split-input-file -verify-diagnostics

func.func @mask_compress_src_and_constant_src(%k: vector<16xi1>, %a: vector<16xf32>) {
  // expected-error@+1 {{cannot use both src and constant_src}}
  %0 = x86.avx512.mask.compress %k, %a, %a constant_src = dense<5.0> : vector<16xf32> : vector<16xf32>, vector<16xf32>
  return
}

// -----

func.func @mask_compress_src_type(%k: vector<16xi1>, %a: vector<16xf32>, %src: vector<16xi32>) {
  // expected-error@+1 {{failed to verify that src and dst have same type}}
  %0 = x86.avx512.mask.compress %k, %a, %src : vector<16xf32>, vector<16xi32>
  return
}

// -----

func.func @mask_compress_constant_src_type(%k: vector<16xi1>, %a: vector<16xf32>) {
  // expected-error@+1 {{failed to verify that constant_src and dst have same type}}
  %0 = x86.avx512.mask.compress %k, %a constant_src = dense<5> : vector<16xi32> : vector<16xf32>
  return
}
