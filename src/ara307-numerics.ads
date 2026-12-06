--  Análise numérica: polinômios, raízes, integração, derivada e
--  probabilidade. Tudo em Long_Float, com tolerâncias explícitas.

package Ara307.Numerics is

   type Poly is array (Natural range <>) of Long_Float;
   --  Coeficientes do maior grau para o menor:
   --  (1.0, 0.0, -4.0) representa x^2 - 4.

   function Eval (P : Poly; X : Long_Float) return Long_Float;
   function Derivative (P : Poly) return Poly;

   function Bisection
     (P : Poly; A, B : Long_Float; Tolerance : Long_Float := 1.0e-10;
      Max_Iterations : Natural := 200) return Root_Result;

   function Newton
     (P : Poly; X0 : Long_Float; Tolerance : Long_Float := 1.0e-10;
      Max_Iterations : Natural := 200) return Root_Result;

   function Simpson
     (P : Poly; A, B : Long_Float; Intervals : Positive := 1000)
      return Long_Float;

   function Central_Derivative
     (P : Poly; X : Long_Float; H : Long_Float := 1.0e-6)
      return Long_Float;

   function Factorial (N : Natural) return Long_Long_Integer;
   function Combination (N, K : Natural) return Long_Long_Integer;
   function Permutation (N, K : Natural) return Long_Long_Integer;

   function Normal_CDF (Z : Long_Float) return Long_Float;
   function Binomial_PMF (N, K : Natural; P : Long_Float) return Long_Float;

end Ara307.Numerics;
