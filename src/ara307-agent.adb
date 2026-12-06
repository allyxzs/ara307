with Ada.Long_Float_Text_IO;
with Ada.Strings.Fixed;
with Ada.Strings.Maps;
with Ada.Text_IO;
with Ara307.Numerics;
with Ara307.Stats;

package body Ara307.Agent is

   use Ada.Strings.Fixed;
   use Ada.Strings.Maps;
   use Ara307.Numerics;
   use Ara307.Stats;

   --  ---------------------------------------------------------- texto

   function Lower (S : String) return String is
   begin
      return Translate (S, Ada.Strings.Maps.To_Mapping
                          ("ABCDEFGHIJKLMNOPQRSTUVWXYZ",
                           "abcdefghijklmnopqrstuvwxyz"));
   end Lower;

   function Trim (S : String) return String is
   begin
      return Trim (S, Ada.Strings.Both);
   end Trim;

   function After (S, Marker : String) return String is
      Pos : constant Natural := Index (S, Marker);
   begin
      if Pos = 0 then
         return S;
      end if;
      return S (Pos + Marker'Length .. S'Last);
   end After;

   function Before (S, Marker : String) return String is
      Pos : constant Natural := Index (S, Marker);
   begin
      if Pos = 0 then
         return S;
      end if;
      return S (S'First .. Pos - 1);
   end Before;

   function After_Last (S, Marker : String) return String is
      Pos : constant Natural := Index (S, Marker, Ada.Strings.Backward);
   begin
      if Pos = 0 then
         return S;
      end if;
      return S (Pos + Marker'Length .. S'Last);
   end After_Last;

   function Before_Last (S, Marker : String) return String is
      Pos : constant Natural := Index (S, Marker, Ada.Strings.Backward);
   begin
      if Pos = 0 then
         return S;
      end if;
      return S (S'First .. Pos - 1);
   end Before_Last;

   function Has (S, Sub : String) return Boolean is
   begin
      return Index (S, Sub) /= 0;
   end Has;

   function Format (Value : Long_Float; Precision : Positive := 10) return String is
      use Ada.Text_IO;
      Buffer : String (1 .. 80);
      Last   : Natural;
   begin
      Ada.Long_Float_Text_IO.Put (Buffer, Value, Aft => Precision, Exp => 0);
      --  Put preenche o buffer; o texto útil termina em Last.
      Last := Buffer'Last;
      while Last > 1 and then Buffer (Last) = ' ' loop
         Last := Last - 1;
      end loop;
      --  Remove zeros à direita: 2.5000000000 -> 2.5 ; 3.000... -> 3
      while Last > 1 and then Buffer (Last) = '0' loop
         Last := Last - 1;
      end loop;
      if Buffer (Last) = '.' then
         Last := Last - 1;
      end if;
      return Trim (Buffer (Buffer'First .. Last));
   end Format;

   function Format_Int (Value : Long_Long_Integer) return String is
   begin
      return Trim (Long_Long_Integer'Image (Value));
   end Format_Int;

   --  ------------------------------------------------------- números

   function Parse_Numbers (Text : String) return Float_Array is
      Max_Numbers : constant Positive := 512;
      Values : Float_Array (1 .. Max_Numbers);
      Count  : Natural := 0;
      Token  : Unbounded_String;
      Ch     : Character;
   begin
      for I in Text'Range loop
         Ch := Text (I);
         if (Ch in '0' .. '9') or Ch = '.' or
           (Ch = '-' and Length (Token) = 0)
         then
            Append (Token, Ch);
         else
            if Length (Token) > 0 then
               Count := Count + 1;
               Values (Count) := Long_Float'Value (To_String (Token));
               Token := Null_Unbounded_String;
            end if;
         end if;
      end loop;
      if Length (Token) > 0 then
         Count := Count + 1;
         Values (Count) := Long_Float'Value (To_String (Token));
      end if;
      if Count = 0 then
         raise Constraint_Error with "Nenhum número encontrado no pedido.";
      end if;
      return Values (1 .. Count);
   end Parse_Numbers;

   function Bracket_Groups (Text : String) return String is
      --  Devolve os grupos [ ... ] separados por ';' para facilitar o parse.
      Result : Unbounded_String;
      Inside : Boolean := False;
   begin
      for Ch of Text loop
         if Ch = '[' then
            Inside := True;
         elsif Ch = ']' then
            Inside := False;
            Append (Result, ";");
         elsif Inside then
            Append (Result, Ch);
         end if;
      end loop;
      return To_String (Result);
   end Bracket_Groups;

   function Parse_Poly (Text : String) return Poly is
      Clean : constant String := Lower (Trim (Text));
      --  "x^2 - 4" -> termos "x^2" e "-4"
      With_Plus : Unbounded_String;
      Degree : Natural := 0;
   begin
      for Ch of Clean loop
         if Ch = ' ' then
            null;
         elsif Ch = '-' then
            Append (With_Plus, "+-");
         else
            Append (With_Plus, Ch);
         end if;
      end loop;
      --  Descobre o grau máximo.
      declare
         S : constant String := To_String (With_Plus);
         Pos : Natural := S'First;
      begin
         while Pos <= S'Last loop
            if S (Pos) = 'x' then
               if Pos + 1 <= S'Last and then S (Pos + 1) = '^' then
                  declare
                     Exp_Start : constant Natural := Pos + 2;
                     Exp_End   : Natural := Exp_Start;
                  begin
                     while Exp_End <= S'Last and then S (Exp_End) in '0' .. '9' loop
                        Exp_End := Exp_End + 1;
                     end loop;
                     Degree := Natural'Max
                       (Degree, Natural'Value (S (Exp_Start .. Exp_End - 1)));
                     Pos := Exp_End;
                  end;
               else
                  Degree := Natural'Max (Degree, 1);
                  Pos := Pos + 1;
               end if;
            else
               Pos := Pos + 1;
            end if;
         end loop;
      end;
      --  Monta os coeficientes (índice 0 = maior grau).
      declare
         Coeffs : Poly (0 .. Degree) := (others => 0.0);
         S      : constant String := To_String (With_Plus);
         Start  : Natural := S'First;
      begin
         for I in S'Range loop
            if S (I) = '+' or I = S'Last then
               declare
                  Last : constant Natural := (if I = S'Last then I else I - 1);
                  Term : constant String :=
                    (if Last >= Start then S (Start .. Last) else "");
                  X_Pos : constant Natural := Index (Term, "x");
               begin
                  if Term'Length > 0 then
                     if X_Pos = 0 then
                        Coeffs (Degree) := Coeffs (Degree)
                          + Long_Float'Value (Term);
                     else
                        declare
                           Coeff_Text : constant String :=
                             (if X_Pos = Term'First then ""
                              elsif X_Pos = Term'First + 1
                                and then Term (Term'First) = '-' then "-1"
                              else Term (Term'First .. X_Pos - 1));
                           Coeff : constant Long_Float :=
                             (if Coeff_Text = "" then 1.0
                              else Long_Float'Value (Coeff_Text));
                           Exp : Natural := 1;
                        begin
                           if X_Pos + 1 <= Term'Last
                             and then Term (X_Pos + 1) = '^'
                           then
                              Exp := Natural'Value (Term (X_Pos + 2 .. Term'Last));
                           end if;
                           Coeffs (Degree - Exp) :=
                             Coeffs (Degree - Exp) + Coeff;
                        end;
                     end if;
                  end if;
               end;
               Start := I + 1;
            end if;
         end loop;
         return Coeffs;
      end;
   end Parse_Poly;

   function Poly_Text (P : Poly) return String is
      Result : Unbounded_String;
   begin
      for I in P'Range loop
         if P (I) /= 0.0 then
            if Length (Result) > 0 then
               Append (Result, (if P (I) > 0.0 then " + " else " - "));
            elsif P (I) < 0.0 then
               Append (Result, "-");
            end if;
            if abs (P (I)) /= 1.0 or I = P'Last then
               Append (Result, Format (abs (P (I))));
            end if;
            if I < P'Last then
               Append (Result, "x");
               if P'Last - I > 1 then
                  Append (Result, "^" & Trim (Natural'Image (P'Last - I)));
               end if;
            end if;
         end if;
      end loop;
      if Length (Result) = 0 then
         return "0";
      end if;
      return To_String (Result);
   end Poly_Text;

   --  -------------------------------------------------------- resultado

   function Make
     (Operation, Prompt, Expression, Answer, Latex : String) return Result
   is
      R : Result;
   begin
      R.Operation := To_Unbounded_String (Operation);
      R.Prompt := To_Unbounded_String (Prompt);
      R.Expression := To_Unbounded_String (Expression);
      R.Answer := To_Unbounded_String (Answer);
      R.Latex := To_Unbounded_String (Latex);
      return R;
   end Make;

   procedure Add_Step (R : in out Result; Step : String) is
   begin
      R.Steps.Append (To_Unbounded_String (Step));
   end Add_Step;

   function Render (R : Result) return String is
      Output : Unbounded_String;
   begin
      Append (Output, "ARA 307 · " & To_String (R.Operation) & ASCII.LF);
      Append (Output, "  Entrada  : " & To_String (R.Expression) & ASCII.LF);
      Append (Output, "  Resultado: " & To_String (R.Answer) & ASCII.LF);
      if not R.Steps.Is_Empty then
         Append (Output, "  Passo a passo:" & ASCII.LF);
         for I in 1 .. Natural (R.Steps.Length) loop
            Append (Output, "    " & Trim (Natural'Image (I)) & ". "
                    & To_String (R.Steps (I)) & ASCII.LF);
         end loop;
      end if;
      Append (Output, "  LaTeX    : " & To_String (R.Latex) & ASCII.LF);
      return To_String (Output);
   end Render;

   --  ------------------------------------------------------- operações

   function Stats_Result
     (Prompt, Low : String; Values : Float_Array) return Result
   is
      R : Result;
   begin
      if Has (Low, "media") then
         R := Make ("Média", Prompt, "n = "
                    & Trim (Natural'Image (Values'Length)),
                    Format (Mean (Values)), "\bar{x} = " & Format (Mean (Values)));
         Add_Step (R, "Somo os valores e divido pela quantidade (n ="
                   & Trim (Natural'Image (Values'Length)) & ").");
      elsif Has (Low, "mediana") then
         R := Make ("Mediana", Prompt, "n = "
                    & Trim (Natural'Image (Values'Length)),
                    Format (Median (Values)), "\tilde{x} = " & Format (Median (Values)));
         Add_Step (R, "Ordeno os valores e tomo o valor central.");
      elsif Has (Low, "desvio") then
         if Has (Low, "amostral") then
            R := Make ("Desvio padrão amostral", Prompt, "n = "
                       & Trim (Natural'Image (Values'Length)),
                       Format (Std_Dev_Sample (Values)),
                       "s = " & Format (Std_Dev_Sample (Values)));
            Add_Step (R, "Uso a variância amostral (divisão por n - 1) e tiro a raiz.");
         else
            R := Make ("Desvio padrão", Prompt, "n = "
                       & Trim (Natural'Image (Values'Length)),
                       Format (Std_Dev_Population (Values)),
                       "\sigma = " & Format (Std_Dev_Population (Values)));
            Add_Step (R, "Calculo a média, as distâncias ao quadrado e tiro a raiz da variância.");
         end if;
      elsif Has (Low, "variancia") or Has (Low, "variância") then
         R := Make ("Variância", Prompt, "n = "
                    & Trim (Natural'Image (Values'Length)),
                    Format (Variance_Population (Values)),
                    "\sigma^2 = " & Format (Variance_Population (Values)));
         Add_Step (R, "Média das distâncias ao quadrado em relação à média.");
      elsif Has (Low, "quartil") then
         R := Make ("Quartis", Prompt, "Q1 / Q3",
                    "Q1 = " & Format (First_Quartile (Values))
                    & ", Q3 = " & Format (Third_Quartile (Values)),
                    "Q_1 = " & Format (First_Quartile (Values))
                    & ",\ Q_3 = " & Format (Third_Quartile (Values)));
         Add_Step (R, "Divido os dados ordenados em quatro partes iguais.");
      elsif Has (Low, "moda") then
         R := Make ("Moda", Prompt, "valores dados",
                    Format (Mode (Values)), "\hat{x} = " & Format (Mode (Values)));
         Add_Step (R, "Conto as repetições e tomo o valor mais frequente.");
      elsif Has (Low, "minimo") or Has (Low, "mínimo") then
         R := Make ("Mínimo", Prompt, "valores dados",
                    Format (Minimum (Values)), "\min = " & Format (Minimum (Values)));
      elsif Has (Low, "maximo") or Has (Low, "máximo") then
         R := Make ("Máximo", Prompt, "valores dados",
                    Format (Maximum (Values)), "\max = " & Format (Maximum (Values)));
      elsif Has (Low, "amplitude") then
         R := Make ("Amplitude", Prompt, "max - min",
                    Format (Maximum (Values) - Minimum (Values)),
                    "A = " & Format (Maximum (Values) - Minimum (Values)));
         Add_Step (R, "Amplitude = maior valor menos o menor valor.");
      else
         R := Make ("Resumo estatístico", Prompt,
                    "n = " & Trim (Natural'Image (Values'Length)),
                    "média = " & Format (Mean (Values))
                    & ", mediana = " & Format (Median (Values))
                    & ", desvio padrão = " & Format (Std_Dev_Population (Values)),
                    "\bar{x} = " & Format (Mean (Values)));
         Add_Step (R, "Média, mediana e desvio padrão do conjunto.");
         Add_Step (R, "Mínimo = " & Format (Minimum (Values))
                   & ", máximo = " & Format (Maximum (Values)) & ".");
      end if;
      return R;
   end Stats_Result;

   function Solve (Prompt : String) return Result is
      Text : constant String := Trim (Prompt);
      Low  : constant String := Lower (Text);
   begin
      if Text = "" then
         raise Constraint_Error with
           "Escreva um pedido, por exemplo: 'media de 2, 4, 6, 8'.";
      end if;

      --  Regressão linear: dois grupos [x] e [y].
      if Has (Low, "regress") then
         declare
            Groups : constant String := Bracket_Groups (Text);
            Numbers : constant Float_Array := Parse_Numbers (Groups);
            Half   : constant Natural := Numbers'Length / 2;
            X      : constant Float_Array := Numbers (1 .. Half);
            Y      : constant Float_Array := Numbers (Half + 1 .. Numbers'Length);
            Fit    : constant Regression_Result := Linear_Regression (X, Y);
            R      : Result := Make
              ("Regressão linear", Prompt, "y = a·x + b",
               "y = " & Format (Fit.Slope) & "·x + " & Format (Fit.Intercept)
               & "  (R² = " & Format (Fit.R_Squared, 4) & ")",
               "y = " & Format (Fit.Slope) & "x + " & Format (Fit.Intercept));
         begin
            Add_Step (R, "Ajusto a reta por mínimos quadrados.");
            Add_Step (R, "Coeficiente angular a = " & Format (Fit.Slope)
                      & ", intercepto b = " & Format (Fit.Intercept) & ".");
            Add_Step (R, "R² = " & Format (Fit.R_Squared, 4)
                      & " mede quanto da variação de y a reta explica.");
            return R;
         end;
      end if;

      --  Raízes de polinômios (bisseção ou Newton).
      if Has (Low, "raiz") or Has (Low, "bissec") or Has (Low, "newton") then
         declare
            Formula0 : constant String := After (Text, " de ");
            Formula : constant String :=
              (if Has (Low, "entre") then Before (Formula0, " entre")
               elsif Has (Low, " em ") then Before (Formula0, " em ")
               else Formula0);
            P : constant Poly := Parse_Poly (Formula);
            R : Result;
         begin
            if Has (Low, "newton") then
               declare
                  X0 : constant Long_Float :=
                    (if Has (Low, " em ") then
                       Parse_Numbers (After_Last (Text, " em ")) (1)
                     else 1.0);
                  Root : constant Root_Result := Newton (P, X0);
               begin
                  R := Make ("Raiz (Newton)", Prompt, Poly_Text (P),
                             Format (Root.Value),
                             "x \approx " & Format (Root.Value));
                  Add_Step (R, "Parto de x0 = " & Format (X0)
                            & " e itero x ← x − f(x)/f'(x).");
                  Add_Step (R, "Convergiu em"
                            & Trim (Natural'Image (Root.Iterations)) & " iterações.");
               end;
            else
               declare
                  Bounds : constant Float_Array :=
                    (if Has (Low, "entre") then
                       Parse_Numbers (After_Last (Text, "entre"))
                     else (1 => -10.0, 2 => 10.0));
                  Root : constant Root_Result :=
                    Bisection (P, Bounds (1), Bounds (2));
               begin
                  R := Make ("Raiz (bisseção)", Prompt, Poly_Text (P),
                             Format (Root.Value),
                             "x \approx " & Format (Root.Value));
                  Add_Step (R, "f(" & Format (Bounds (1)) & ") e f("
                            & Format (Bounds (2))
                            & ") têm sinais opostos, então há raiz no intervalo.");
                  Add_Step (R, "Divido o intervalo ao meio até a tolerância 1e-10 ("
                            & Trim (Natural'Image (Root.Iterations))
                            & " iterações).");
               end;
            end if;
            return R;
         end;
      end if;

      --  Integração numérica (Simpson).
      if Has (Low, "integral") then
         declare
            Formula0 : constant String := After (Text, " de ");
            Formula : constant String :=
              (if Has (Low, " de ") then Before_Last (Formula0, " de ")
               else Formula0);
            Bounds : constant Float_Array :=
              Parse_Numbers (After_Last (Text, " de "));
            P : constant Poly := Parse_Poly (Formula);
            Value : Long_Float;
            R : Result;
         begin
            if Bounds'Length < 2 then
               raise Constraint_Error with
                 "Informe os limites: integral de x^2 de 0 a 1.";
            end if;
            Value := Simpson (P, Bounds (1), Bounds (2));
            R := Make
              ("Integral numérica (Simpson)", Prompt, Poly_Text (P),
               Format (Value),
               "\int_{" & Format (Bounds (1)) & "}^{" & Format (Bounds (2))
               & "} = " & Format (Value));
            Add_Step (R, "Aplico a regra de Simpson com 1000 intervalos.");
            Add_Step (R, "Integro " & Poly_Text (P) & " de "
                      & Format (Bounds (1)) & " até " & Format (Bounds (2)) & ".");
            return R;
         end;
      end if;

      --  Derivada numérica.
      if Has (Low, "derivada") then
         declare
            Formula0 : constant String := After (Text, " de ");
            Formula : constant String :=
              (if Has (Low, " em ") then Before (Formula0, " em ")
               else Formula0);
            Point : constant Long_Float :=
              (if Has (Low, " em ") then
                 Parse_Numbers (After_Last (Text, " em ")) (1)
               else 0.0);
            P : constant Poly := Parse_Poly (Formula);
            Value : constant Long_Float := Central_Derivative (P, Point);
            R : Result := Make
              ("Derivada numérica", Prompt, Poly_Text (P),
               Format (Value), "f'(" & Format (Point) & ") = " & Format (Value));
         begin
            Add_Step (R, "Uso diferenças centrais com h = 1e-6 em x = "
                      & Format (Point) & ".");
            return R;
         end;
      end if;

      --  Contagem.
      if Has (Low, "fatorial") then
         declare
            N : constant Natural :=
              Natural (Parse_Numbers (After (Text, " de ")) (1));
            R : Result := Make
              ("Fatorial", Prompt, Trim (Natural'Image (N)) & "!",
               Format_Int (Factorial (N)),
               Trim (Natural'Image (N)) & "! = " & Format_Int (Factorial (N)));
         begin
            Add_Step (R, "Multiplico todos os inteiros de 1 até"
                      & Trim (Natural'Image (N)) & ".");
            return R;
         end;
      end if;
      if Has (Low, "combinacao") or Has (Low, "combinação") then
         declare
            Nums : constant Float_Array := Parse_Numbers (Text);
            R : Result := Make
              ("Combinação", Prompt,
               "C(" & Format (Nums (1), 1) & ", " & Format (Nums (2), 1) & ")",
               Format_Int (Combination (Natural (Nums (1)), Natural (Nums (2)))),
               "C = " & Format_Int (Combination (Natural (Nums (1)), Natural (Nums (2)))));
         begin
            Add_Step (R, "C(n, k) = n! / (k! · (n − k)!).");
            return R;
         end;
      end if;
      if Has (Low, "permutacao") or Has (Low, "permutação") then
         declare
            Nums : constant Float_Array := Parse_Numbers (Text);
            R : Result := Make
              ("Permutação", Prompt,
               "P(" & Format (Nums (1), 1) & ", " & Format (Nums (2), 1) & ")",
               Format_Int (Permutation (Natural (Nums (1)), Natural (Nums (2)))),
               "P = " & Format_Int (Permutation (Natural (Nums (1)), Natural (Nums (2)))));
         begin
            Add_Step (R, "P(n, k) = n! / (n − k)!.");
            return R;
         end;
      end if;

      --  Probabilidade.
      if Has (Low, "normal") then
         declare
            Z : constant Long_Float := Parse_Numbers (Text) (1);
            R : Result := Make
              ("Probabilidade normal", Prompt, "P(Z ≤ " & Format (Z) & ")",
               Format (Normal_CDF (Z), 6),
               "P(Z \leq " & Format (Z) & ") = " & Format (Normal_CDF (Z), 6));
         begin
            Add_Step (R, "Uso a aproximação de Abramowitz–Stegun para a CDF normal padrão.");
            return R;
         end;
      end if;
      if Has (Low, "binomial") then
         declare
            Nums : constant Float_Array := Parse_Numbers (Text);
            Value : constant Long_Float :=
              Binomial_PMF (Natural (Nums (1)), Natural (Nums (2)), Nums (3));
            R : Result := Make
              ("Probabilidade binomial", Prompt,
               "P(X = " & Format (Nums (2), 1) & ")",
               Format (Value, 6),
               "P = " & Format (Value, 6));
         begin
            Add_Step (R, "P(X = k) = C(n, k) · p^k · (1 − p)^(n − k).");
            return R;
         end;
      end if;

      --  Estatística descritiva (padrão quando há uma lista de números).
      declare
         Values : constant Float_Array := Parse_Numbers (Text);
      begin
         return Stats_Result (Prompt, Low, Values);
      end;

   exception
      when Constraint_Error =>
         raise;
      when others =>
         raise Constraint_Error with
           "Não consegui interpretar esse pedido. Tente 'media de 2, 4, 6, 8' ou " &
           "'raiz de x^2 - 4 entre 0 e 3'.";
   end Solve;

end Ara307.Agent;
