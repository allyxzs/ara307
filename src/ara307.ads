--  ARA 307 — agente especializado em análise numérica e estatística.
--  Pacote raiz: tipos comuns a todo o projeto.

package Ara307 is

   Version : constant String := "0.1.0";
   Author  : constant String := "allyxzs";
   Name    : constant String := "ARA 307";

   type Float_Array is array (Positive range <>) of Long_Float;

   type Regression_Result is record
      Slope     : Long_Float := 0.0;
      Intercept : Long_Float := 0.0;
      R_Squared : Long_Float := 0.0;
   end record;

   type Root_Result is record
      Value      : Long_Float := 0.0;
      Iterations : Natural    := 0;
      Converged  : Boolean    := False;
   end record;

end Ara307;
