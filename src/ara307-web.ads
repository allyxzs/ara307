--  Interface web local do ARA 307 (GNAT.Sockets, biblioteca padrão).
--  GET / serve a página; POST /api/solve resolve o pedido em JSON.

package Ara307.Web is

   procedure Serve (Port : Positive := 3070);

end Ara307.Web;
