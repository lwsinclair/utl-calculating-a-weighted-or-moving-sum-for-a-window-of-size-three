/* Calculating a weighted (moving) sum for a window of size three
   Derived from: utl-calculating-a-weighted-or-moving-sum-for-a-window-of-size-three.sas
   Problem: apply weights (0.1, 0.3, 0.6) to a rolling sum of VAL*WGT over window=3 */

options validvarname=upcase;

/* Input: create the HAVE dataset with inline data */
data have;
  array wgtvec[3] _temporary_ (0.1 0.3 0.6);
  input val;
  idx = mod(_n_-1, 3) + 1;
  wgt = wgtvec[idx];
  valxwgt = val * wgt;
  drop idx;
cards4;
1
1
1
2
2
2
;;;;
run;

/* Process: compute the weighted moving sum in pure SAS using lag functions.
   weighted_series = lag2(valxwgt) + lag1(valxwgt) + valxwgt (once 3 obs are available) */
data want;
  set have;
  lag1_vxw = lag1(valxwgt);
  lag2_vxw = lag2(valxwgt);
  if _n_ >= 3 then weighted_series = lag2_vxw + lag1_vxw + valxwgt;
  drop lag1_vxw lag2_vxw;
run;

/* Output: merge original and computed weighted series, print results */
data addvar;
  merge have want(keep=weighted_series);
run;

proc print data=addvar;
  title "Weighted Moving Sum (window=3)";
run;
