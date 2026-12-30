@ Importation des constantes symboliques WIDTH, HEIGHT, BYTES, BYTES_PER_LINE
#include "image_bits_include.h"

.global symetrie_octet
.global permuter_cols
.global symetrie_axe_v
.global permuter_lignes
.global symetrie_axe_h

.text

@ r0 : parametre reçu adresse
@ r1 : variable locale octet

#ifndef C_SYMETRIE_OCTET
#ifndef SYMTAB

@ Version avec opérations bit à bit
symetrie_octet:
    push {r1}           @ Sauvegarde r1
    ldrb r1, [r0]       @ Charge l'octet à inverser
    
    @ Echange des quartets adjacents
    and r2, r1, #0xF0   @ Masque quartet haut
    and r3, r1, #0x0F   @ Masque quartet bas
    orr r1, r3, lsl #4, r2, lsr #4
    
    @ Echange des doublets adjacents
    and r2, r1, #0xCC   @ Masque doublet haut
    and r3, r1, #0x33   @ Masque doublet bas
    orr r1, r3, lsl #2, r2, lsr #2
    
    @ Echange des bits adjacents
    and r2, r1, #0xAA   @ Masque bit impair
    and r3, r1, #0x55   @ Masque bit pair
    orr r1, r3, lsl #1, r2, lsr #1
    
    strb r1, [r0]       @ Stocke l'octet inversé
    pop {r1}            @ Restaure r1
    bx lr               @ Retour

#else  // SYMTAB

@ Version tabulée
symetrie_octet:
    ldrb r1, [r0]       @ Charge l'octet
    ldr r2, =sym_table  @ Charge l'adresse de la table
    ldrb r1, [r2, r1]   @ Récupère l'octet inversé
    strb r1, [r0]       @ Stocke l'octet inversé
    bx lr               @ Retour

sym_table: .byte 0x00, 0x80, 0x40, 0xC0, 0x20, 0xA0, 0x60, 0xE0
           .byte 0x10, 0x90, 0x50, 0xD0, 0x30, 0xB0, 0x70, 0xF0
           .byte 0x08, 0x88, 0x48, 0xC8, 0x28, 0xA8, 0x68, 0xE8
           .byte 0x18, 0x98, 0x58, 0xD8, 0x38, 0xB8, 0x78, 0xF8
           @ ... (compléter le reste de la table)

#endif  // SYMTAB
#endif  // C_SYMETRIE_OCTET

@ r0 : parametre tab
@ r1 : parametre col

#ifndef C_PERMUTER_COLS
permuter_cols:
    push {r4-r5}        @ Sauvegarde des registres
    add r2, r0, r1      @ Adresse de la colonne de gauche
    ldr r3, adr_bytes_per_line
    sub r3, r3, #1
    sub r3, r3, r1
    add r3, r0, r3      @ Adresse de la colonne de droite
    
    ldrb r4, [r2]       @ Charge l'octet gauche
    ldrb r5, [r3]       @ Charge l'octet droit
    strb r5, [r2]       @ Échange les octets
    strb r4, [r3]
    
    pop {r4-r5}         @ Restaure les registres
    bx lr               @ Retour

adr_bytes_per_line: .word BYTES_PER_LINE
#endif // C_PERMUTER_COLS

@ r0 : paramètre image

#ifndef C_SYMETRIE_AXE_V
symetrie_axe_v:
    push {r4-r7, lr}    @ Sauvegarde des registres
    mov r4, r0          @ Sauvegarde de l'adresse de l'image
    mov r5, #0          @ Compteur de lignes
    
    ligne_loop:
        mov r0, r4      @ Adresse de la ligne courante
        mov r1, #0      @ Colonne de départ
        
        colonne_loop:
            bl permuter_cols @ Permute les colonnes
            add r1, r1, #1  @ Incrémente la colonne
            ldr r6, adr_bytes_per_line
            lsr r6, r6, #1  @ BYTES_PER_LINE/2
            cmp r1, r6
            blt colonne_loop
        
        ldr r6, adr_bytes_per_line
        add r4, r4, r6  @ Passe à la ligne suivante
        add r5, r5, #1  @ Incrémente le compteur de lignes
        ldr r6, adr_height
        cmp r5, r6
        blt ligne_loop
    
    pop {r4-r7, pc}     @ Restaure les registres et retour

adr_height: .word HEIGHT
#endif // C_SYMETRIE_AXE_V

@ r0 : tab
@ r1 : li

#ifndef C_PERMUTER_LIGNES
permuter_lignes:
    push {r4-r5}        @ Sauvegarde des registres
    ldr r2, adr_height
    sub r2, r2, #1
    sub r2, r2, r1      @ Index de la ligne symétrique
    
    ldr r3, adr_bytes_per_line
    mul r4, r1, r3      @ Offset de la ligne courante
    mul r5, r2, r3      @ Offset de la ligne symétrique
    add r4, r0, r4      @ Adresse de la ligne courante
    add r5, r0, r5      @ Adresse de la ligne symétrique
    
    mov r1, #0          @ Compteur de colonnes
    colonne_loop_perm:
        ldrb r2, [r4, r1] @ Charge octet ligne courante
        ldrb r3, [r5, r1] @ Charge octet ligne symétrique
        strb r3, [r4, r1] @ Échange les octets
        strb r2, [r5, r1]
        add r1, r1, #1   @ Incrémente la colonne
        cmp r1, r3
        blt colonne_loop_perm
    
    pop {r4-r5}         @ Restaure les registres
    bx lr               @ Retour
#endif // C_PERMUTER_LIGNES

@ r0 : paramètre image

#ifndef C_SYMETRIE_AXE_H
symetrie_axe_h:
    push {r4-r6, lr}    @ Sauvegarde des registres
    mov r4, r0          @ Sauvegarde de l'adresse de l'image
    mov r5, #0          @ Compteur de lignes (0 à HEIGHT/2-1)
    
    ldr r6, adr_height
    lsr r6, r6, #1      @ HEIGHT/2
    
    ligne_loop_h:
        mov r0, r4      @ Adresse de la ligne courante
        mov r1, r5      @ Index de la ligne
        bl permuter_lignes @ Permute avec la ligne symétrique
        ldr r0, adr_bytes_per_line
        add r4, r4, r0  @ Passe à la ligne suivante
        add r5, r5, #1  @ Incrémente le compteur de lignes
        cmp r5, r6
        blt ligne_loop_h
    
    pop {r4-r6, pc}     @ Restaure les registres et retour
#endif // C_SYMETRIE_AXE_H