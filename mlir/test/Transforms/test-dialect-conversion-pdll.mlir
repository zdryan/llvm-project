// RUN: mlir-opt %s -test-dialect-conversion-pdll -split-input-file -verify-diagnostics | FileCheck %s

// CHECK-LABEL: @TestSingleConversion
func.func @TestSingleConversion() {
  // CHECK: "test.cast"() : () -> f64
  // CHECK-NEXT: "test.return"() : () -> ()
  %result = "test.cast"() : () -> (i64)
  "test.return"() : () -> ()
}

// CHECK-LABEL: @TestLingeringConversion
func.func @TestLingeringConversion() -> i64 {
  // CHECK: %[[ORIG_CAST:.*]] = "test.cast"() : () -> f64
  // CHECK: %[[MATERIALIZE_CAST:.*]] = builtin.unrealized_conversion_cast %[[ORIG_CAST]] : f64 to i64
  // CHECK-NEXT: return %[[MATERIALIZE_CAST]] : i64
  %result = "test.cast"() : () -> (i64)
  return %result : i64
}

// -----

// The `i64` result makes `test.op_q` illegal, so that the pattern is applied.
// CHECK-LABEL: @TestInferredResultType
func.func @TestInferredResultType(%arg0: tensor<f32>, %arg1: tensor<f32>) {
  // CHECK: "test.op_with_infer_type_if"(%{{.*}}, %{{.*}}) : (tensor<f32>, tensor<f32>) -> tensor<f32>
  %result = "test.op_q"(%arg0, %arg1) : (tensor<f32>, tensor<f32>) -> i64
  "test.return"() : () -> ()
}

// -----

// The rewrite fails if the result type of a created op cannot be inferred.
func.func @TestFailedResultTypeInference(%arg0: tensor<f32>, %arg1: tensor<f16>) {
  // expected-error@+2 {{operand type mismatch 'tensor<f32>' vs 'tensor<f16>'}}
  // expected-error@+1 {{failed to legalize operation 'test.op_q'}}
  %result = "test.op_q"(%arg0, %arg1) : (tensor<f32>, tensor<f16>) -> i64
  "test.return"() : () -> ()
}
