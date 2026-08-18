extends Node
## Global signal bus for decoupling systems that shouldn't reference each
## other directly (e.g. an enemy in the world reacting to a combat result
## without needing to know about CombatUI).

signal combat_ended(victory: bool)
