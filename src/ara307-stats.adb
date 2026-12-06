with Ada.Numerics.Long_Elementary_Functions;

package body Ara307.Stats is

   use Ada.Numerics.Long_Elementary_Functions;

   function Sorted (Values : Float_Array) return Float_Array is
      Result : Float_Array := Values;
      Temp   : Long_Float;
   begin
      for I in Result'First .. Result'Last - 1 loop
         for J in I + 1 .. Result'Last loop
            if Result (J) < Result (I) then
               Temp := Result (I);
               Result (I) := Result (J);
               Result (J) := Temp;
            end if;
         end loop;
      end loop;
      return Result;
   end Sorted;

   function Mean (Values : Float_Array) return Long_Float is
      Sum : Long_Float := 0.0;
   begin
      for V of Values loop
         Sum := Sum + V;
      end loop;
      return Sum / Long_Float (Values'Length);
   end Mean;

   function Median_Of (Values : Float_Array) return Long_Float is
      S : constant Float_Array := Sorted (Values);
      N : constant Natural := S'Length;
   begin
      if N mod 2 = 1 then
         return S (S'First + N / 2);
      else
         return (S (S'First + N / 2 - 1) + S (S'First + N / 2)) / 2.0;
      end if;
   end Median_Of;

   function Median (Values : Float_Array) return Long_Float is
   begin
      return Median_Of (Values);
   end Median;

   function Minimum (Values : Float_Array) return Long_Float is
      Result : Long_Float := Values (Values'First);
   begin
      for V of Values loop
         if V < Result then
            Result := V;
         end if;
      end loop;
      return Result;
   end Minimum;

   function Maximum (Values : Float_Array) return Long_Float is
      Result : Long_Float := Values (Values'First);
   begin
      for V of Values loop
         if V > Result then
            Result := V;
         end if;
      end loop;
      return Result;
   end Maximum;

   function Variance_Population (Values : Float_Array) return Long_Float is
      M   : constant Long_Float := Mean (Values);
      Sum : Long_Float := 0.0;
   begin
      for V of Values loop
         Sum := Sum + (V - M) ** 2;
      end loop;
      return Sum / Long_Float (Values'Length);
   end Variance_Population;

   function Variance_Sample (Values : Float_Array) return Long_Float is
      M   : constant Long_Float := Mean (Values);
      Sum : Long_Float := 0.0;
   begin
      if Values'Length < 2 then
         raise Constraint_Error with "Amostra precisa de ao menos 2 valores";
      end if;
      for V of Values loop
         Sum := Sum + (V - M) ** 2;
      end loop;
      return Sum / Long_Float (Values'Length - 1);
   end Variance_Sample;

   function Std_Dev_Population (Values : Float_Array) return Long_Float is
   begin
      return Sqrt (Variance_Population (Values));
   end Std_Dev_Population;

   function Std_Dev_Sample (Values : Float_Array) return Long_Float is
   begin
      return Sqrt (Variance_Sample (Values));
   end Std_Dev_Sample;

   function Mode (Values : Float_Array) return Long_Float is
      Best_Value : Long_Float := Values (Values'First);
      Best_Count : Natural := 0;
   begin
      for V of Values loop
         declare
            Count : Natural := 0;
         begin
            for W of Values loop
               if W = V then
                  Count := Count + 1;
               end if;
            end loop;
            if Count > Best_Count then
               Best_Count := Count;
               Best_Value := V;
            end if;
         end;
      end loop;
      return Best_Value;
   end Mode;

   function First_Quartile (Values : Float_Array) return Long_Float is
      S : constant Float_Array := Sorted (Values);
      N : constant Natural := S'Length;
   begin
      return Median_Of (S (S'First .. S'First + N / 2 - 1));
   end First_Quartile;

   function Third_Quartile (Values : Float_Array) return Long_Float is
      S : constant Float_Array := Sorted (Values);
      N : constant Natural := S'Length;
   begin
      if N mod 2 = 1 then
         return Median_Of (S (S'First + N / 2 + 1 .. S'Last));
      else
         return Median_Of (S (S'First + N / 2 .. S'Last));
      end if;
   end Third_Quartile;

   function Linear_Regression
     (X : Float_Array; Y : Float_Array) return Regression_Result
   is
      Mx     : constant Long_Float := Mean (X);
      My     : constant Long_Float := Mean (Y);
      Sxy    : Long_Float := 0.0;
      Sxx    : Long_Float := 0.0;
      Syy    : Long_Float := 0.0;
      Result : Regression_Result;
   begin
      if X'Length /= Y'Length then
         raise Constraint_Error with "X e Y precisam ter o mesmo tamanho";
      end if;
      for I in 1 .. X'Length loop
         declare
            Xi : constant Long_Float := X (X'First + I - 1);
            Yi : constant Long_Float := Y (Y'First + I - 1);
         begin
            Sxy := Sxy + (Xi - Mx) * (Yi - My);
            Sxx := Sxx + (Xi - Mx) ** 2;
            Syy := Syy + (Yi - My) ** 2;
         end;
      end loop;
      if Sxx = 0.0 then
         raise Constraint_Error with "X sem variação: regressão indefinida";
      end if;
      Result.Slope := Sxy / Sxx;
      Result.Intercept := My - Result.Slope * Mx;
      if Syy > 0.0 then
         Result.R_Squared := (Sxy * Sxy) / (Sxx * Syy);
      end if;
      return Result;
   end Linear_Regression;

end Ara307.Stats;
