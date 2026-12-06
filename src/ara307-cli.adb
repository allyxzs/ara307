with Ada.Exceptions;
with Ada.Strings.Unbounded;
with Ada.Text_IO;
with Ara307.Agent;
with Ara307.Web;

package body Ara307.CLI is

   use Ada.Strings.Unbounded;
   use Ada.Text_IO;

   Banner : constant String :=
     ASCII.LF &
     "    ___    ____  ___       _____ ____  _____" & ASCII.LF &
     "   /   |  / __ \/   |     |__  // __ \/ __  /" & ASCII.LF &
     "  / /| | / /_/ / /| |      /_ </ / / / /_/ /" & ASCII.LF &
     " / ___ |/ _, _/ ___ |    ___/ / /_/ /\__, /" & ASCII.LF &
     "/_/  |_/_/ |_/_/  |_|   /____/\____//____/" & ASCII.LF &
     "        análise numérica e estatística em Ada" & ASCII.LF;

   Examples : constant array (Positive range <>) of Unbounded_String :=
     (To_Unbounded_String ("media de 2, 4, 6, 8"),
      To_Unbounded_String ("desvio padrao de 2, 4, 4, 4, 5, 5, 7, 9"),
      To_Unbounded_String ("regressao de [1, 2, 3] e [2, 3, 4]"),
      To_Unbounded_String ("raiz de x^2 - 4 entre 0 e 3"),
      To_Unbounded_String ("integral de x^2 de 0 a 1"),
      To_Unbounded_String ("derivada de x^2 em 3"),
      To_Unbounded_String ("fatorial de 5"),
      To_Unbounded_String ("probabilidade normal de 1.96"));

   procedure Answer (Prompt : String) is
      R : constant Agent.Result := Agent.Solve (Prompt);
   begin
      Put_Line (Agent.Render (R));
   exception
      when E : Constraint_Error =>
         Put_Line (Standard_Error,
                   "Não consegui resolver isso: "
                   & Ada.Exceptions.Exception_Message (E));
   end Answer;

   procedure Run (Arguments : String) is
   begin
      if Arguments = "--serve" or else
        (Arguments'Length > 8
         and then Arguments (Arguments'First .. Arguments'First + 7) = "--serve ")
      then
         Ara307.Web.Serve (Port => 3070);
         return;
      end if;

      if Arguments /= "" then
         Answer (Arguments);
         return;
      end if;

      Put_Line (Banner);
      Put_Line ("Exemplos:");
      for Example of Examples loop
         Put_Line ("  • " & To_String (Example));
      end loop;
      Put_Line (ASCII.LF & "Digite 'sair' para encerrar." & ASCII.LF);
      loop
         Put ("ARA 307 › ");
         declare
            Line : constant String := Get_Line;
         begin
            exit when Line = "sair" or Line = "exit" or Line = "quit";
            if Line /= "" then
               Answer (Line);
               New_Line;
            end if;
         end;
      end loop;
   exception
      when End_Error =>
         null;
   end Run;

end Ara307.CLI;
