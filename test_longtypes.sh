#!/bin/bash
# DummyC long/int型・識別子テスト
# 使い方: dummyc-lab で bash test_longtypes.sh

PASS=0
FAIL=0

run() {
  local name="$1"
  local src="$2"
  local want="$3"
  local f="lt_tmp.dc"
  printf '%s' "$src" > "$f"
  rm -f lt_tmp.ll
  ./dcc "$f" > /dev/null 2>&1
  if [ ! -f lt_tmp.ll ]; then
    printf '  FAIL  %-26s (compile error)\n' "$name"
    FAIL=$((FAIL+1))
    return
  fi
  lli lt_tmp.ll > /dev/null 2>&1
  local got=$?
  if [ "$got" = "$want" ]; then
    printf '  ok    %-26s %s\n' "$name" "$got"
    PASS=$((PASS+1))
  else
    printf '  FAIL  %-26s got %s, want %s\n' "$name" "$got" "$want"
    FAIL=$((FAIL+1))
  fi
}

echo "=== long / 64bit リテラル ==="
run "long overflow fix" 'long f(){ long x; x = 3000000000; return x; } int main(){ long y; y = f(); if(y > 2000000000){ return 1; } return 0; }' 1
run "long boundary"     'long f2(){ long x; x = 9223372036854775000; return x; } int main(){ long y; y = f2(); if(y == 9223372036854775000){ return 1; } return 0; }' 1
run "long small val"    'long f3(){ long x; x = 100; return x; } int main(){ long y; y = f3(); if(y == 100){ return 1; } return 0; }' 1

echo ""
echo "=== int / long 混在 ==="
run "int long mix" 'int add_int(int a, int b){ return a + b; } long add_long(long a, long b){ return a + b; } int main(){ int i; long l; int r1; long r2; long l2; i = 10; l = 3000000000; r1 = add_int(i, 20); if(r1 == 30){} else{ return 0; } r2 = add_long(l, 100); if(r2 == 3000000100){} else{ return 0; } l2 = i; if(l2 == 10){} else{ return 0; } if(l > i){ return 1; } return 0; }' 1

echo ""
echo "=== アンダースコア識別子 ==="
run "underscore ident" 'int add_int(int a, int b){ return a + b; } int main(){ int my_var; int _tmp; int result_1; my_var = 5; result_1 = add_int(my_var, 10); if(result_1 == 15){} else{ return 0; } _tmp = add_int(1, 2); if(_tmp == 3){} else{ return 0; } return 1; }' 1

rm -f lt_tmp.dc lt_tmp.ll
echo ""
echo "=============================="
printf "  pass: %d   fail: %d\n" "$PASS" "$FAIL"
echo "=============================="
