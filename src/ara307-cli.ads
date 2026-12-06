--  Interface de linha de comando do ARA 307.

package Ara307.CLI is

   procedure Run (Arguments : String);
   --  Pergunta única quando Arguments não é vazio; modo conversa
   --  quando é vazio. "--serve" e "--port N" sobem a interface web.

end Ara307.CLI;
