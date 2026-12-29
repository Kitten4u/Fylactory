class_name Player extends CharacterBody2D

# World Variables
@export var gravity : float = 980
@export var waterMultiplier : float = 1
@export var airMultiplier : float = 1
@export var fireMultiplier : float = 1
@export var earthMultiplier : float = 1

@onready var attackArea : AttackArea = %AttackArea

# Player Stats
var moveSpeed : float 
var jumpHeight : float 
var health : float 
var attack : float
var direction : Vector2 = Vector2.RIGHT

# State Machine Variables
var states : Array [PlayerState]
var currentState : PlayerState : 
	get : return states.front()
var previousState : PlayerState :
	get : return states[1]

func _ready() -> void:
	initialize_states()
	update_stats()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("build_mode"):
		if $BuildArea.visible == false:
			$BuildArea.show()
			FactoryGlobal.isGridOn = true
		else:
			$BuildArea.hide()
			FactoryGlobal.isGridOn = false
	update_direction()
	change_states(currentState.process(delta))

func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta
	change_states(currentState.physics_process(delta))
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	change_states(currentState.handle_input(event))
	
	#if event is InputEventKey and event.pressed:
		#if event.keycode == KEY_1:
			#SceneManager.transition_scene("uid://4akkatlkrs4p", targetAreaName, get_offset(body), "Left")

func initialize_states() -> void:
	for state in %States.get_children():
		if state is PlayerState:
			states.append(state)
			state.player = self
	
	if states.size() == 0:
		return
	
	change_states(currentState)
	currentState.enter()
	$Label.text = currentState.name

func change_states(newState: PlayerState) -> void:
	if newState == null or newState == currentState:
		return
	
	if currentState:
		currentState.exit()
	
	states.push_front(newState)
	currentState.enter()
	states.resize(2)
	$Label.text = currentState.name

func update_direction() -> void:
	var previousDirection = direction
	var xDirection = Input.get_axis("Left", "Right")
	direction = Vector2(xDirection, 0)
	
	if previousDirection.x != direction.x:
		%AttackArea.flip(direction.x)
	

func update_stats() -> void:
	moveSpeed = FactoryGlobal.waterAmount
	jumpHeight = FactoryGlobal.airAmount
	health = FactoryGlobal.earthAmount
	attack = FactoryGlobal.fireAmount
	if moveSpeed <= 0:
		moveSpeed = 500
	if jumpHeight <= 0:
		jumpHeight = 800
	#if attack <= 0:
		#attack = 1
	attackArea.damage = attack
	print("New Player Stats")
	print("Water: " + str(moveSpeed))
	print("Fire: " + str(attack))
	print("Earth: " + str(health))
	print("Air: " + str(jumpHeight))
