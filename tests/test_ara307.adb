--  Testes do ARA 307 (harness próprio, sem dependências).
--  Compila com: make test

with Ada.Strings.Unbounded;
with Ada.Text_IO;
with Ara307.Agent;
with Ara307.Numerics;
with Ara307.Stats;

procedure Test_Ara307 is

   use Ada.Strings.Unbounded;
   use Ada.Text_IO;
   use Ara307.Agent;

   Passed : Natural := 0;
   Failed : Natural := 0;

   procedure Check (Name : String; Condition : Boolean) is
   begin
      if Condition then
         Passed := Passed + 1;
         Put_Line ("ok - " & Name);
      else
         Failed := Failed + 1;
         Put_Line ("FALHOU - " & Name);
      end if;
   end Check;

   procedure Check_Close
     (Name : String; Got, Expected : Long_Float; Tolerance : Long_Float := 1.0e-9)
   is
   begin
      Check (Name, abs (Got - Expected) <= Tolerance);
   end Check_Close;

   Agent_Instance : Ara307.Agent.Result;

   function Answer (Prompt : String) return String is
   begin
      return To_String (Solve (Prompt).Answer);
   end Answer;

begin
   Put_Line ("ARA 307 — testes");

   --  Estatística descritiva
   Check_Close ("media de 2,4,6,8 = 5",
                Ara307.Stats.Mean ((2.0, 4.0, 6.0, 8.0)), 5.0);
   Check_Close ("mediana de 1,3,5,7 = 4",
                Ara307.Stats.Median ((1.0, 3.0, 5.0, 7.0)), 4.0);
   Check_Close ("desvio padrao do exemplo classico = 2",
                Ara307.Stats.Std_Dev_Population
                  ((2.0, 4.0, 4.0, 4.0, 5.0, 5.0, 7.0, 9.0)), 2.0);
   Check_Close ("moda de 1,2,2,3 = 2",
                Ara307.Stats.Mode ((1.0, 2.0, 2.0, 3.0)), 2.0);
   Check_Close ("amplitude de 1,5,9 = 8",
                Ara307.Stats.Maximum ((1.0, 5.0, 9.0))
                - Ara307.Stats.Minimum ((1.0, 5.0, 9.0)), 8.0);

   --  Regressão linear: y = x + 1
   declare
      Fit : constant Ara307.Regression_Result :=
        Ara307.Stats.Linear_Regression ((1.0, 2.0, 3.0), (2.0, 3.0, 4.0));
   begin
      Check_Close ("regressao: slope = 1", Fit.Slope, 1.0);
      Check_Close ("regressao: intercepto = 1", Fit.Intercept, 1.0);
      Check_Close ("regressao: R2 = 1", Fit.R_Squared, 1.0);
   end;

   --  Análise numérica
   Check_Close ("bissecao de x^2-4 em [0,3] = 2",
                Ara307.Numerics.Bisection
                  ((1.0, 0.0, -4.0), 0.0, 3.0).Value, 2.0, 1.0e-8);
   Check_Close ("newton de x^2-4 a partir de 1 = 2",
                Ara307.Numerics.Newton
                  ((1.0, 0.0, -4.0), 1.0).Value, 2.0, 1.0e-8);
   Check_Close ("simpson de x^2 em [0,1] = 1/3",
                Ara307.Numerics.Simpson ((1.0, 0.0, 0.0), 0.0, 1.0),
                1.0 / 3.0, 1.0e-9);
   Check_Close ("derivada de x^2 em 3 = 6",
                Ara307.Numerics.Central_Derivative
                  ((1.0, 0.0, 0.0), 3.0), 6.0, 1.0e-4);
   Check ("fatorial de 5 = 120",
          Ara307.Numerics.Factorial (5) = 120);
   Check ("combinacao de 10 e 3 = 120",
          Ara307.Numerics.Combination (10, 3) = 120);
   Check_Close ("normal CDF de 0 = 0.5",
                Ara307.Numerics.Normal_CDF (0.0), 0.5, 1.0e-6);
   Check_Close ("normal CDF de 1.96 ~ 0.975",
                Ara307.Numerics.Normal_CDF (1.96), 0.975, 0.001);

   --  O agente, de ponta a ponta (pedidos em português)
   Check ("agente: media", Answer ("media de 2, 4, 6, 8") = "5");
   Check ("agente: desvio padrao",
          Answer ("desvio padrao de 2, 4, 4, 4, 5, 5, 7, 9") = "2");
   Check ("agente: raiz por bissecao",
          Answer ("raiz de x^2 - 4 entre 0 e 3") = "2");
   Check ("agente: integral",
          Answer ("integral de x^2 de 0 a 1") = "0.3333333333");
   Check ("agente: fatorial", Answer ("fatorial de 5") = "120");
   Check ("agente: combinacao",
          Answer ("combinacao de 10 e 3") = "120");

   Agent_Instance := Solve ("media de 2, 4, 6, 8");
   Check ("agente: resposta tem passos",
          Natural (Agent_Instance.Steps.Length) > 0);
   Check ("agente: resposta tem latex",
          To_String (Agent_Instance.Latex)'Length > 0);

   New_Line;
   Put_Line ("Passaram:" & Natural'Image (Passed)
             & "  Falharam:" & Natural'Image (Failed));
   if Failed > 0 then
      raise Program_Error with "testes falharam";
   end if;
end Test_Ara307;
