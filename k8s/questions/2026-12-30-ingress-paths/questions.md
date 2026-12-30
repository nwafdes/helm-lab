# Ingress paths, 30 December 2026

For lab 05. Answer from memory first, then send your answers to your agent to check.

**Status:** not answered yet

1. The path is `/shop(/|$)(.*)` and the target is `/$2`. What does the pod receive for `/shop`, `/shop/` and `/shop/items/7`?
2. Change the target to `/$1`. What does it receive for `/shop/items/7` now?
3. Does `/api(/|$)(.*)` match `/api-docs`? Why?
4. The path is `/v(1|2)/(.*)`. For `/v2/users`, what are `$1` and `$2`?
5. Ingress A has the path `/cart`, as `Prefix`. Ingress B, on the same hostname, adds `rewrite-target`. Where does `/cartoon` go before and after B is added?
6. `/shop` works through the Ingress, but gives 404 when you call the pod directly. Is something broken?
7. You get an app you've never seen. Name three places to find its paths without reading its code.
