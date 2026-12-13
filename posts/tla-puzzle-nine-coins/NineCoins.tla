---- MODULE NineCoins ----
EXTENDS Naturals, FiniteSets

CONSTANTS coins, mock_coin, max_weights

ASSUME /\ coins \subseteq Nat
       /\ IsFiniteSet(coins)
       /\ mock_coin \in Nat
       /\ mock_coin \in coins
       /\ max_weights \in Nat

VARIABLES suspect, weights_count, last_comparison

TypeComparisionResult == { "right", "eq", "left" }

TypeComparision ==
  [left:SUBSET coins,
    right:SUBSET coins,
    result:TypeComparisionResult \cup { "none" }
  ]

TypeOK ==
  /\ suspect \subseteq coins
  /\ last_comparison \in TypeComparision
  /\ weights_count \in 0 .. max_weights

Init ==
  /\ suspect = coins
  /\ last_comparison = [ left |-> {}, right |-> {}, result |-> "none" ]
  /\ weights_count = 0

CanCompare(left, right) == /\ left \subseteq coins
                           /\ right \subseteq coins
  /\ ( left \cap right ) = {}
  /\ Cardinality(left) = Cardinality(right)
  /\ Cardinality(left) > 0

HasMock(t) == mock_coin \in t

Compare(left, right) == CASE ~HasMock(left) /\ ~HasMock(right) -> "eq"
                        [] HasMock(left) -> "left"
                        [] HasMock(right) -> "right"

UpdateSuspects(suspects, left, right, result) ==
  CASE result = "eq" -> suspects \ ( left \cup right )
  [] result = "left" -> suspects \cap left
  [] result = "right" -> suspects \cap right

Weigh ==
  \E right \in SUBSET coins:
    \E left \in SUBSET ( coins \ right ):
      /\ CanCompare(left, right)
      /\ LET result == Compare(left, right)
         IN /\ suspect' = UpdateSuspects(suspect, left, right, result)
            /\ weights_count' = weights_count + 1
            /\ last_comparison' =
                 [ left |-> left, right |-> right, result |-> result ]
Solved ==
  /\ Cardinality(suspect) = 1

vars == << suspect, weights_count, last_comparison >>

KnowledgeCorrect ==
  /\ mock_coin \in suspect

GoalNotReached ==
  /\ ~Solved

BudgetSufficient ==
  /\ ~( weights_count = max_weights /\ ~Solved )

CanContinueWeighting ==
  /\ ~Solved
  /\ weights_count < max_weights

Next ==
  \/ CanContinueWeighting /\ Weigh

Spec == Init /\ [][Next]_vars

StateView == << suspect, weights_count >>
====