# Lab 06: the cinema paths

A predict lab, so there is nothing to fix and no flag. Say what each request does before you send it, then run the lab and compare.

One hostname, `cinema.lab-06.internal`, and three Ingresses:

```text
main     no annotations
  /                      Prefix                  -> front
  /film                  Prefix                  -> films
  /posters/archive       Prefix                  -> films
bar      no annotations
  /bar(/|$)              ImplementationSpecific  -> bar
booking  rewrite-target: /$2
  /seats(/|$)(.*)        ImplementationSpecific  -> seats
  /posters(/|$)([^/]*)   ImplementationSpecific  -> posters
```

The pages each app knows. N is a number, and anything else is a 404:

```text
front    /   /filmmakers   /barista
films    /film/N   /posters/archive/N
bar      /bar   /bar/menu
seats    /   /N   /N/N
posters  /   /N   /N/large
```

**Predict** which app gets each request, which path its pod receives, and whether the answer is 200 or 404:

1. `/film/7`
2. `/filmmakers`
3. `/barista`
4. `/bar/menu`
5. `/seats`
6. `/seats/4/12`
7. `/Seats/4`
8. `/posters/9/large`
9. `/posters/archive/2019`

These two are asked straight from inside the cluster, without the Ingress. **What does each one prove, and what doesn't it prove?**

10. `http://seats/seats/4/12` gives 404
11. `http://front/filmmakers` gives 200

**Goal:** 11 answers, sent before you run anything. A rewrite replaces the whole path, so read each regex slowly.

After you've sent them:

```bash
bash k8s/labs/lab-06-cinema-paths/setup.sh
kubectl -n lab-06 logs deploy/visitor -f
```

**Rules**

- No AI and no web search, except the [ingress-nginx page on path matching](https://kubernetes.github.io/ingress-nginx/user-guide/ingress-path-matching/).
- Send your answers first. The script and its log show the results.

**Send back:** the 11 answers first. After the run, what surprised you, whether you needed help, and about how long it took.
