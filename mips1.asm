.data
    # Auth Data
    staff_passwords:    .word 1111, 2222, 3333, 4444, 5555
    staff_names:        .asciiz "Mr. Smith   ", "Ms. Johnson ", "Mr. Williams", "Ms. Brown   ", "Mr. Davis   "
    
    # Student Database (Capacity: 10)
    max_students:       .word 10
    students_count:     .word 0
    student_names:      .space 200      # 10 students * 20 bytes each
    student_fees:       .word 0,0,0,0,0,0,0,0,0,0
    student_marks:      .word 0,0,0,0,0,0,0,0,0,0
    
    # Menus & Prompts
    main_menu:          .asciiz "\n--- SMS MENU ---\n1. Admission\n2. Pay Fee\n3. Mark Attendance\n4. Enter Marks\n5. Summary\n6. Exit\nChoice: "
    prompt_name:        .asciiz "Enter Student Name (max 20 chars): "
    prompt_id:          .asciiz "Enter Student ID (1-10): "
    id_assigned:        .asciiz "Admission Successful! Assigned ID: "
    err_full:           .asciiz "\nError: School is at full capacity (10 students).\n"
    err_not_found:      .asciiz "\nError: Student ID not registered yet.\n"
    
    # Generic Messages
    welcome_msg:        .asciiz "\n=== School System Login ===\n"
    prompt_pass:        .asciiz "Password: "
    login_success:      .asciiz "\nWelcome, "
    fee_prompt:         .asciiz "Enter Fee Amount: $"
    marks_prompt:       .asciiz "Enter Marks (0-100): "
    attendance_ok:      .asciiz "Attendance marked for ID "
    newline:            .asciiz "\n"

.text
.globl main

main:
    li $v0, 4
    la $a0, welcome_msg
    syscall

login_loop:
    li $v0, 4
    la $a0, prompt_pass
    syscall
    li $v0, 5
    syscall
    move $t0, $v0
    
    la $t1, staff_passwords
    li $t2, 0
check_p:
    beq $t2, 5, login_fail
    lw $t3, ($t1)
    beq $t0, $t3, login_ok
    addi $t1, $t1, 4
    addi $t2, $t2, 1
    j check_p

login_fail:
    j login_loop

login_ok:
    li $v0, 4
    la $a0, login_success
    syscall
    # (Name printing omitted for brevity, same as previous version)

menu:
    li $v0, 4
    la $a0, main_menu
    syscall
    li $v0, 5
    syscall
    move $s0, $v0

    beq $s0, 1, do_admission
    beq $s0, 2, do_fees
    beq $s0, 3, do_attendance
    beq $s0, 4, do_marks
    beq $s0, 5, do_summary
    beq $s0, 6, exit
    j menu

# ================= OPERATIONS =================

do_admission:
    lw $t0, students_count
    lw $t1, max_students
    beq $t0, $t1, school_full
    
    # Get Name
    li $v0, 4
    la $a0, prompt_name
    syscall
    
    # Calculate address for name: student_names + (count * 20)
    mul $t2, $t0, 20
    la $a0, student_names
    add $a0, $a0, $t2
    li $a1, 20
    li $v0, 8           # Read String
    syscall
    
    # Confirm ID
    li $v0, 4
    la $a0, id_assigned
    syscall
    addi $t0, $t0, 1    # ID is count + 1
    move $a0, $t0
    li $v0, 1
    syscall
    
    sw $t0, students_count
    j menu

school_full:
    li $v0, 4
    la $a0, err_full
    syscall
    j menu

do_fees:
    jal find_student    # Returns index in $v1
    blt $v1, 0, menu    # If -1, return to menu
    
    li $v0, 4
    la $a0, fee_prompt
    syscall
    li $v0, 5
    syscall
    
    # Store in student_fees[index]
    mul $t2, $v1, 4
    la $t3, student_fees
    add $t3, $t3, $t2
    lw $t4, ($t3)
    add $t4, $t4, $v0
    sw $t4, ($t3)
    j menu

do_attendance:
    jal find_student
    blt $v1, 0, menu
    
    li $v0, 4
    la $a0, attendance_ok
    syscall
    move $a0, $v1
    addi $a0, $a0, 1
    li $v0, 1
    syscall
    j menu

do_marks:
    jal find_student
    blt $v1, 0, menu
    
    li $v0, 4
    la $a0, marks_prompt
    syscall
    li $v0, 5
    syscall
    
    mul $t2, $v1, 4
    la $t3, student_marks
    add $t3, $t3, $t2
    sw $v0, ($t3)
    j menu

# Helper: Validates ID and returns Index
find_student:
    li $v0, 4
    la $a0, prompt_id
    syscall
    li $v0, 5
    syscall
    move $t0, $v0      # $t0 = Requested ID
    
    lw $t1, students_count
    # Check if 1 <= ID <= students_count
    blt $t0, 1, not_found
    bgt $t0, $t1, not_found
    
    sub $v1, $t0, 1    # Index = ID - 1
    jr $ra

not_found:
    li $v0, 4
    la $a0, err_not_found
    syscall
    li $v1, -1
    jr $ra

do_summary:
    # Basic summary of counts (Looping through arrays to print names can be added)
    li $v0, 4
    la $a0, newline
    syscall
    lw $a0, students_count
    li $v0, 1
    syscall
    la $a0, id_assigned # Just a label reuse
    li $v0, 4
    syscall
    j menu

exit:
    li $v0, 10
    syscall