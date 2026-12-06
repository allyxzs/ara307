with Ada.Numerics;
with Ada.Numerics.Long_Elementary_Functions;

package body Ara307.Numerics is

   use Ada.Numerics.Long_Elementary_Functions;

   function Eval (P : Poly; X : Long_Float) return Long_Float is
      --  Método de Horner.
      Result : Long_Float := 0.0;
   begin
      for C of P loop
         Result := Result * X + C;
      end loop;
      return Result;
   end Eval;

   function Derivative (P : Poly) return Poly is
      Degree : constant Natural := P'Length - 1;
      Result : Poly (0 .. Degree - 1);
   begin
      if Degree = 0 then
         return (0 => 0.0);
      end if;
      for I in 0 .. Degree - 1 loop
         Result (I) := P (I) * Long_Float (Degree - I);
      end loop;
      return Result;
   end Derivative;

   function Bisection
     (P : Poly; A, B : Long_Float; Tolerance : Long_Float := 1.0e-10;
      Max_Iterations : Natural := 200) return Root_Result
   is
      Lo   : Long_Float := A;
      Hi   : Long_Float := B;
      Mid  : Long_Float;
      Flo  : constant Long_Float := Eval (P, Lo);
      Iter : Natural := 0;
   begin
      if Flo = 0.0 then
         return (Value => Lo, Iterations => 0, Converged => True);
      end if;
      if Eval (P, Hi) = 0.0 then
         return (Value => Hi, Iterations => 0, Converged => True);
      end if;
      if (Flo > 0.0) = (Eval (P, Hi) > 0.0) then
         raise Constraint_Error with
           "f(a) e f(b) têm o mesmo sinal: bisseção não se aplica";
      end if;
      while Iter < Max_Iterations loop
         Mid := (Lo + Hi) / 2.0;
         Iter := Iter + 1;
         if abs (Eval (P, Mid)) < Tolerance or else (Hi - Lo) / 2.0 < Tolerance then
            return (Value => Mid, Iterations => Iter, Converged => True);
         end if;
         if (Eval (P, Mid) > 0.0) = (Flo > 0.0) then
            Lo := Mid;
         else
            Hi := Mid;
         end if;
      end loop;
      return (Value => Mid, Iterations => Iter, Converged => False);
   end Bisection;

   function Newton
     (P : Poly; X0 : Long_Float; Tolerance : Long_Float := 1.0e-10;
      Max_Iterations : Natural := 200) return Root_Result
   is
      Dp   : constant Poly := Derivative (P);
      X    : Long_Float := X0;
      Next : Long_Float;
      Iter : Natural := 0;
   begin
      while Iter < Max_Iterations loop
         declare
            Slope : constant Long_Float := Eval (Dp, X);
         begin
            if Slope = 0.0 then
               raise Constraint_Error with
                 "Derivada zerou: Newton não pode continuar";
            end if;
            Next := X - Eval (P, X) / Slope;
         end;
         Iter := Iter + 1;
         if abs (Next - X) < Tolerance then
            return (Value => Next, Iterations => Iter, Converged => True);
         end if;
         X := Next;
      end loop;
      return (Value => X, Iterations => Iter, Converged => False);
   end Newton;

   function Simpson
     (P : Poly; A, B : Long_Float; Intervals : Positive := 1000)
      return Long_Float
   is
      N : Positive := Intervals;
      H : Long_Float;
      Sum : Long_Float;
   begin
      if N mod 2 = 1 then
         N := N + 1;  -- Simpson exige um número par de intervalos
      end if;
      H := (B - A) / Long_Float (N);
      Sum := Eval (P, A) + Eval (P, B);
      for I in 1 .. N - 1 loop
         if I mod 2 = 0 then
            Sum := Sum + 2.0 * Eval (P, A + Long_Float (I) * H);
         else
            Sum := Sum + 4.0 * Eval (P, A + Long_Float (I) * H);
         end if;
      end loop;
      return Sum * H / 3.0;
   end Simpson;

   function Central_Derivative
     (P : Poly; X : Long_Float; H : Long_Float := 1.0e-6)
      return Long_Float
   is
   begin
      return (Eval (P, X + H) - Eval (P, X - H)) / (2.0 * H);
   end Central_Derivative;

   function Factorial (N : Natural) return Long_Long_Integer is
      Result : Long_Long_Integer := 1;
   begin
      for I in 2 .. N loop
         Result := Result * Long_Long_Integer (I);
      end loop;
      return Result;
   end Factorial;

   function Combination (N, K : Natural) return Long_Long_Integer is
      Result : Long_Long_Integer := 1;
      Small  : constant Natural := Natural'Min (K, N - K);
   begin
      if K > N then
         raise Constraint_Error with "K não pode ser maior que N";
      end if;
      for I in 1 .. Small loop
         Result := Result * Long_Long_Integer (N - Small + I) / Long_Long_Integer (I);
      end loop;
      return Result;
   end Combination;

   function Permutation (N, K : Natural) return Long_Long_Integer is
      Result : Long_Long_Integer := 1;
   begin
      if K > N then
         raise Constraint_Error with "K não pode ser maior que N";
      end if;
      for I in 0 .. K - 1 loop
         Result := Result * Long_Long_Integer (N - I);
      end loop;
      return Result;
   end Permutation;

   function Normal_CDF (Z : Long_Float) return Long_Float is
      --  Aproximação de Abramowitz–Stegun para a CDF normal padrão.
      T : constant Long_Float := 1.0 / (1.0 + 0.2316419 * abs (Z));
      Poly_Erf : constant Long_Float :=
        T * (0.319381530 + T * (-0.356563782 +
             T * (1.781477937 + T * (-1.821255978 + T * 1.330274429))));
      Density : constant Long_Float :=
        Exp (-(Z * Z) / 2.0) / Sqrt (2.0 * Ada.Numerics.Pi);
      Tail : constant Long_Float := Density * Poly_Erf;
   begin
      if Z >= 0.0 then
         return 1.0 - Tail;
      else
         return Tail;
      end if;
   end Normal_CDF;

   function Binomial_PMF (N, K : Natural; P : Long_Float) return Long_Float is
   begin
      if P < 0.0 or P > 1.0 then
         raise Constraint_Error with "p precisa estar entre 0 e 1";
      end if;
      return Long_Float (Combination (N, K)) * (P ** K) * ((1.0 - P) ** (N - K));
   end Binomial_PMF;

end Ara307.Numerics;
