--  O agente: interpreta pedidos em português e resolve com os motores
--  de estatística (Ara307.Stats) e análise numérica (Ara307.Numerics).

with Ada.Containers.Vectors;
with Ada.Strings.Unbounded;

package Ara307.Agent is

   use Ada.Strings.Unbounded;

   package Step_Vectors is new Ada.Containers.Vectors
     (Index_Type => Positive, Element_Type => Unbounded_String);

   type Result is record
      Operation  : Unbounded_String;
      Prompt     : Unbounded_String;
      Expression : Unbounded_String;
      Answer     : Unbounded_String;
      Latex      : Unbounded_String;
      Steps      : Step_Vectors.Vector;
   end record;

   function Solve (Prompt : String) return Result;
   --  Levanta Constraint_Error com mensagem em português quando o
   --  pedido não pode ser interpretado ou resolvido.

   function Format (Value : Long_Float; Precision : Positive := 10) return String;
   function Render (R : Result) return String;

end Ara307.Agent;
