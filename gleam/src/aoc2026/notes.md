# Notes

## Day 8

Given a seed length $n$, we have 
```
s1 s2 ... sn | s1 | s3 s2 | s6 s5 s4 | s10 s9 s8 s7 | ...
```
So the first block ends at $n+1$, the next at $n+3$, then $n+7$, $n+11$ etc; these are the triangular numbers. 

To find which block the $i$th character of the password is in, take the [triangular root](https://en.wikipedia.org/wiki/Triangular_number#Triangular_roots_and_tests_for_triangular_numbers) $t$ of $i-n$, 
```math
t = \frac{\sqrt{8i+1}-1}{2}
```
The ceiling of that gives the block for the number and calculating the difference between that's triangular number and $i$ gives $i$'s relative position, given the numbers are reversed. Add that to $t$ and you have the position of the previous generation character for the password.

Work these backwards until within the seed length and return the original character.
