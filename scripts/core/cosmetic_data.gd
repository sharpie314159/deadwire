class_name CosmeticData
extends Resource
## One thing to wear. Every one is earned: by a feat counted in the profile, or handed
## out by a quest or achievement under its own id. Nothing is sold.

@export var id: StringName
## charm, finish, trim, livery, trail or card.
@export var kind: StringName
@export var title: String
## How it is earned, in words.
@export var how: String
## A feat the achievement tracker counts; empty if only handed out under this id.
@export var stat: StringName
@export var goal: int = 1
@export var colour: Color = Color.WHITE
@export var order: int = 0
