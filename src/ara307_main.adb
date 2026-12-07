--  Ponto de entrada do ARA 307.
--  Uso: ara307 "media de 2, 4, 6, 8" | ara307 | ara307 --serve

with Ada.Command_Line;
with Ada.Strings.Unbounded;
with Ara307.CLI;

procedure Ara307_Main is
   use Ada.Command_Line;
   Arguments : Ada.Strings.Unbounded.Unbounded_String;
begin
   for I in 1 .. Argument_Count loop
      if I > 1 then
         Ada.Strings.Unbounded.Append (Arguments, " ");
      end if;
      Ada.Strings.Unbounded.Append (Arguments, Argument (I));
   end loop;
   Ara307.CLI.Run (Ada.Strings.Unbounded.To_String (Arguments));
end Ara307_Main;
