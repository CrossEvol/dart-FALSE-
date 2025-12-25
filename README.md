# Intro

A sample command-line application with an entrypoint in `bin/`, library code
in `lib/`, and example unit test in `test/`.

# False 
[zserge impl](https://zserge.com/posts/too-many-forths/)
[esolang/FALSE](https://esolangs.org/wiki/FALSE)

## rule
```txt
      STACK     STACK           
CMD   BEFORE    AFTER           EXAMPLE          DESCRIPTION
-------------------------------------------------------------------------
{..}  -                                          { this is a comment }
[..]  -         function        [1+]             { (lambda (x) (+ x 1)) }
a..z  -         varadr          a                { use a: or a; }
A..Z  -         value of a..z   A                { [1+]a: 3 A! }
1..9  -         value           1                { 1 }
'c    -         value           'A               { 65 }
:     n,varadr  -               1a:              { a:=1 }
;     varadr    varvalue        a;               { a }
!     function  -               f;!              { f() }
+     n1,n1     n1+n2           1 2+             { 1+2 }
-     n1,n2     n1-n2           1 2-             { 1-2 }
*     n1,n2     n1*n2           1 2*             { 1*2 }
/     n1,n2     n1/n2           1 2/             { 1/2 }
_     n         -n              1_               { -1 }
<     n1,n2     n1<n2           3 2<             { 3<2 }
=     n1,n1     n1=n2           1 2=~            { 1<>2 }
>     n1,n2     n1>n2           1 2>             { 1>2 }
&     n1,n2     n1 and n2       1 2&             { 1&2 }
|     n1,n2     n1 or n2        1 2|             { 1|2 }
~     n         not n           0~               { 0,1 }
$     n         n,n             1$               { dupl. top stack }
%     n         -               1%               { del. top stack }
\     n1,n2     n2,n1           1 2\             { swap }
@     n,n1,n2   n1,n2,n         1 2 3@           { rot }
ø     n         nth item        2ø               { dup 2nd stack item }
?     bool,fun  -               a;2=[1f;!]?      { if a=2 then f(1) }
#     bool,fun  -               1[$100<][1+]#    { while a<100 do a:=a+1 }
.     n         -               1.               { printnum(1) }
".."  -         string          "hi!"            { printstr("hi!") }
,     ch        -               10,              { putc(10) }
^     -         ch              ^                { getc() }
ß     -         -               ß                { flush buffered I/O }
```

## impl

### structure
```mermaid
classDiagram
    class False {
        - vars: [i32; 128]
        - stack: Stack~i32~
        - ret: Stack~i32~
        - output: ~u8~[]
        - input: ~u8~[]
        + new(smem, rmem) False
        +eval(code) Option~i32~
    }

    class Stack~T~ {
        +new(mem) Stack
        +push(item) Option~T~
        +pop() Option~T~
        +pick(index) Option~T~
    }

    False "1" --> "1" Stack : stack (数据栈)
    False "1" --> "1" Stack : ret (返回栈)
    False "1" --> "*" i32 : vars (变量数组)
    False "1" --> "*" u8 : output
    False "1" --> "*" u8 : input
```
### verify number or function 
see whether it has the `!` follow it , only execute mark can convert the address to function, or it should be a simple number