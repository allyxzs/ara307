--  Estatística descritiva e regressão linear (mínimos quadrados).

package Ara307.Stats is

   function Mean (Values : Float_Array) return Long_Float;
   function Median (Values : Float_Array) return Long_Float;
   function Minimum (Values : Float_Array) return Long_Float;
   function Maximum (Values : Float_Array) return Long_Float;
   function Variance_Population (Values : Float_Array) return Long_Float;
   function Variance_Sample (Values : Float_Array) return Long_Float;
   function Std_Dev_Population (Values : Float_Array) return Long_Float;
   function Std_Dev_Sample (Values : Float_Array) return Long_Float;
   function Mode (Values : Float_Array) return Long_Float;
   function First_Quartile (Values : Float_Array) return Long_Float;
   function Third_Quartile (Values : Float_Array) return Long_Float;

   function Linear_Regression
     (X : Float_Array; Y : Float_Array) return Regression_Result;

   function Sorted (Values : Float_Array) return Float_Array;

end Ara307.Stats;
