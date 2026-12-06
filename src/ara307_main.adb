with Ada.Command_Line;
with Ara307.CLI;

procedure Ara307_Main is
   Arguments : constant String := Ada.Command_Line.Argument (1);
begin
   Ara307.CLI.Run (Arguments);
exception
   when Constraint_Error =>
      Ara307.CLI.Run ("");
end Ara307_Main;
