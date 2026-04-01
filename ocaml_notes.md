## let ... in 
`let ... in` defines and limit the scope of variables - `local scope`

```
let x = 5 in
let y = x + 3 in
print_int y
```
- `x` and `y` are `local variable`s

## let
`let` alone defines the variable with `module/global scope`
```
let x = 5 
let y = x + 3 
let () = print_int y
```
- `x` and `y` are `top-level variable`s

## string_of_int x 
val : int -> string <br>
eg : string_of_int 5

## top-level function
- defined directly in the module, not defined inside another function or expression

## Functor in Ocaml
- a function that takes a module and creates a module<br>
eg : `module ST = Map.Make(String)` gives a module<br>
`Map.make` is a built-in Ocaml functor<br>
- `String` is a module with a specific data type (`string`) and a compare function (`String.compare`), so compatible for `Map.Make`
- Ocaml variables are immutable 
- `ST.add key value map` does not modify an existing map in place, instead :
    - You hand it a key
    - You hand it a value
    - You hand it the old map instance
    - It builds and returns a **brand new map** instance containing the old data plus the new entry
- `ST.empty` : creates an empty string-keyed map
- `ST.find_opt key map` : searches for a string key

- eta is the outer environment
- etap is the inner environment

```
module ST = Map.Make(String)
type env_t = Temp.temp ST.t
```
- `ST.t` is the primary data type of the map created 
- `ST.t` is a dictionary where the keys are strings
- `env_t` is a dictionary that maps `string`s to `Temp.temp` s 

## fold_right
` val fold_right : ('a -> 'b -> 'b ) -> 'a list -> 'b -> 'b`<br>

eg : `fold_right op [a;b;c] init` gives `a op (b op (c op init))`

## Hashtabl
`module HT = Hashtbl.Make(Int)`<br>
here,<br> 
- `Hashtbl` is a module provided by the Ocaml Standard Library.<br>
**In OCaml, modules can act like namespaces that contain types, functions, values, and even other modules or functors.**<br>
- `Make` is a functor that lives inside the `Hashtbl` module.
- `Int` (not `int` which is a primitive data type) is a module in the SL which wraps the `int` type alongside some useful functions like `Int.equal`, `Int.compare` etc. is the input to the `Make` functor. 
    - The module passed to the `Make` functor of `Hashtabl` should perfectly match the `Hashtabl.HashedType` signature
    - To be a valid `HashedType`, the module must provide three specific things:

        - type t (The type of the key)

        - val equal : t -> t -> bool (A function to check if two keys are equal)

        - val hash : t -> int (A function to convert the key into a hash integer)

- `HT` is our output module which is optimized for integer keys. (eg : hash function specific for integer keys)<br>

<br>

`let my_table = Hashtable.create 10`
<br>
This will also give a hashtable of size 10 but it is `polymorphic` with a "magic" generic hashing function - accepts keys of any type - means no type safety.<br>

To create a monomorphic hashtable with strict type safety (accepts only int keys)
```
module HT = Hashtbl.Make(Int)  (*module's name should start with Capital*)
my_hash_table = HT.create 10
HT.add my_hash_table int_key value
```

## type signature
`val name = type` is the value declaration or type signature<br>
This might be inside a `.mli`(interface files) or `sig...end`(defining module signature)<br>
- `val` is the Promise or the Interface
- `let` is the Delivery or the Implementation

## begin...end
`begin...end` is a parentheses for blocks of code<br>
eg : 
```
if not (checkEdgeExists node1 node2) then begin
    HT.replace adj node1 (node2 :: getAdj g node1);
    HT.replace adj node2 (node1 :: getAdj g node2)
end
```
