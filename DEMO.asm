; =================================================================
; MULTI-LAP RUNNING & LED DISPLAY TEST FOR SCOMP
; LEDs   (&H001): Displays running or full status of laps 12..1 (bits 11..0)
; Hex1   (&H005): Displays current lap number
; Hex0   (&H004): Displays Lap 1 timer value
; =================================================================
ORG 0 

START:
	; RESET all timers 
	LOADi 0 
	OUT  SW_RESET

TEST_1: ; Test for running lap 1 on startup
	OUT 	SW_PLAY ; Start first timer (same as current lap)
	
	; Run lap for 5 seconds
	DELAY1:
		CALL LAP1_SHOW ;show lap1 time
		
		IN SW_LAP1
		AND time_mask
		ADDI -100
		JNEG DELAY1 ;loop if not 10 seconds
	
TEST_2: ; Test to check if moving to the next lap works
	OUT SW_LAP ; play next LAP
	
	; RESET and PLAY LAP 1 
	LOAD LAP_RESET 
	OUT SW_LAP1 
	LOAD LAP_PLAY
	OUT SW_LAP1
			   
	;Use lap 1 to control delay
	DELAY2:
		CALL LAP2_SHOW
		
		IN SW_LAP1
		AND time_mask
		ADDI -100
		JNEG DELAY2 ;loop if not 10 seconds
		
	LOAD LAP_PAUSE 
	OUT SW_LAP2 
		
TEST_3: ; Test manually setting a lap's value and pausing it
	; RESET and PLAY LAP 4 
	LOAD LAP_MANUAL3 
	OUT SW_LAP4 
	LOAD LAP_PLAY
	OUT SW_LAP4
			   
			   
	; RESET and PLAY LAP 1 
	LOAD LAP_RESET 
	OUT SW_LAP1 
	LOAD LAP_PLAY
	OUT SW_LAP1
	
	;Use lap 1 to control delay
	DELAY3:
		CALL LAP4_SHOW
		
		IN SW_LAP1
		AND time_mask
		ADDI -60
		JNEG DELAY3 ;loop if not 6 seconds
		
	; PAUSE and LAP 4 
	LOAD LAP_PAUSE 
	OUT SW_LAP4 
	
	;--SHOW PAUSED LAP--
		; RESET and PLAY LAP 1 
		LOAD LAP_RESET 
		OUT SW_LAP1 
		LOAD LAP_PLAY
		OUT SW_LAP1
		
		;Use lap 1 to control delay
		DELAY4:
			CALL LAP4_SHOW
			
			IN SW_LAP1
			AND time_mask
			ADDI -40
			JNEG DELAY4 ;loop if not 4 seconds
	
TEST_4: ; Test overwriting an already used lap slot
	OUT SW_LAP ;play next LAP
	OUT SW_LAP ;skip to lap 4
	
	; RESET and PLAY LAP 1 
		LOAD LAP_RESET 
		OUT SW_LAP1 
		LOAD LAP_PLAY
		OUT SW_LAP1
		
		;Use lap 1 to control delay
		DELAY5:
			CALL LAP4_SHOW
			
			IN SW_LAP1
			AND time_mask
			ADDI -100
			JNEG DELAY5 ;loop if not 10 seconds
TEST_5: ; Test looping around past Lap 12
	OUT SW_LAP ;5
	OUT SW_LAP ;6
	OUT SW_LAP ;7
	OUT SW_LAP ;8
	OUT SW_LAP ;9
	OUT SW_LAP ;10
	OUT SW_LAP ;11
	OUT SW_LAP ;12
	OUT SW_LAP ;1
	OUT SW_LAP ;skip to lap 2
	
	; RESET and PLAY LAP 1 
		LOAD LAP_RESET 
		OUT SW_LAP1 
		LOAD LAP_PLAY
		OUT SW_LAP1
		
		;Use lap 1 to control delay
		DELAY6:
			CALL LAP2_SHOW
			
			IN SW_LAP1
			AND time_mask
			ADDI -100
			JNEG DELAY6 ;loop if not 10 seconds
	
TEST_6: 
	OUT SW_LAP ;play next LAP

	; RESET and PLAY LAP 1 
		LOAD LAP_RESET 
		OUT SW_LAP1 
		LOAD LAP_PLAY
		OUT SW_LAP1
		
		;Use lap 1 to control delay
		DELAY7:
			CALL FINISH_SHOW
			
			IN SW_LAP1
			AND time_mask
			ADDI -100
			JNEG DELAY7 ;loop if not 10 seconds
	
	
FINISH: 
	CALL LAP1_SHOW
	OUT SW_RESET ;reset all (all laps will be empty)

	JUMP FINISH

; =================================================================
; Subroutines 
; =================================================================
LAP1_SHOW:
	;--SHOW--
		; --- Show running status of all laps ---
		IN 		SW_STATUS ; Reads B11-B0 = if lap is running (12 down to 1) 
		OUT  	LEDs 
		
		; --- Update Hex Displays with current lap ---    	
		LOADi 	1   ;Lap number 1
		OUT     HEX1    
		
		; --- Update current lap time --- 
		IN      SW_LAP1       ; Read Lap 1 time
		AND 	time_mask
		OUT     HEX0     

	RETURN
	
LAP2_SHOW:
	;--SHOW--
		; --- Show running status of all laps ---
		IN 		SW_STATUS ; Reads B11-B0 = if lap is running (12 down to 1) 
		OUT  	LEDs 
		
		; --- Update Hex Displays with current lap ---    	
		LOADi 	2   ;Lap number 2
		OUT     HEX1    
		
		; --- Update current lap time --- 
		IN      SW_LAP2       ; Read Lap 2 time
		AND 	time_mask
		OUT     HEX0     

	RETURN

LAP4_SHOW:
	;--SHOW--
		; --- Show running status of all laps ---
		IN 		SW_STATUS ; Reads B11-B0 = if lap is running (12 down to 1) 
		OUT  	LEDs 
		
		; --- Update Hex Displays with current lap ---    	
		LOADi 	4   ;Lap number 4
		OUT     HEX1    
		
		; --- Update current lap time --- 
		IN      SW_LAP4       ; Read Lap 4 time
		AND 	time_mask
		OUT     HEX0     

	RETURN

FINISH_SHOW:
	;--SHOW--
		; --- Show full status of all laps ---
		IN 		SW_FULL ; Reads B11-B0 = if laps full (12 down to 1) 
		OUT  	LEDs 
		
		; --- Update Hex Displays with current lap ---    	
		IN      SW_LAP_Num   ; Read current lap number from &H073
		OUT     HEX1    
		
		; --- Update current lap time --- 
		IN      SW_LAP3       ; Read Lap 3 time
		AND 	time_mask
		OUT     HEX0        

	RETURN
		
; =================================================================
; Constants 
; =================================================================
ORG     &H0F0

; --- I/O Address Definitions ---
LEDs            EQU &H001    ; LED output port (16-bit, lowest 12 bits = laps 12..1)
HEX0            EQU &H004    ; Hex display 0 (Lap timer)
HEX1            EQU &H005    ; Hex display 1 (Lap number)

;--- consts----
time_mask: DW &B0111111111111111

;OUT commands to run 
SW_RESET        EQU &H070    ; Write: Reset all
SW_PLAY   		EQU &H071    ; Write: Play current lap
SW_PAUSE        EQU &H072    ; Write: Pause
SW_LAP   		EQU &H073    ; Write: Next lap

;IN commands to read info
SW_FULL     	EQU &H070    ; Read: Indicate which timers are full
SW_CURR_STATUS  EQU &H071    ; Read: Indicate if current timer is running
SW_STATUS       EQU &H072    ; Read: Indicate which timers are running
SW_LAP_NUM   	EQU &H073    ; Read: Output current lap number

;LAP SELECT
SW_LAP1         	EQU &H074    ; Lap 1 Timer (0x74)
SW_LAP2         	EQU &H075	 ; Lap 2 Timer (0x75)
SW_LAP3         	EQU &H076	 ; Lap 3 Timer (0x76)
SW_LAP4         	EQU &H077    ; ...
SW_LAP5         	EQU &H078	
SW_LAP6         	EQU &H079	 
SW_LAP7         	EQU &H07A    
SW_LAP8         	EQU &H07B	 
SW_LAP9         	EQU &H07C
SW_LAP10         	EQU &H07D  
SW_LAP11        	EQU &H07E	
SW_LAP12        	EQU &H07F	 
	 
;LAP FUNCTIONS
LAP_RESET:			DW &B0000000000000000
LAP_PLAY:			DW &B0100000000000000
LAP_PAUSE:			DW &B1000000000000000
LAP_MANUAL:			DW &B1100000000000000

LAP_MANUAL3:			DW &B1100000000100000
