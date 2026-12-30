#include "image_bits_include.h"

                .text

                .balign 4

#ifndef C_AFFICHER_CONTENU
                .global  afficher_contenu

afficher_contenu:
                push    {r4-r8, lr}         @ Sauvegarde des registres

                @ Initialisation
                mov     r4, r0              @ Sauvegarde adresse de base
                ldr     r5, =BYTES          @ Total bytes à afficher
                mov     r6, #12             @ LINE_LENGTH = 12

                @ Affiche l'en-tête
                ldr     r0, =str_width
                ldr     r1, =WIDTH
                bl      afficher_entier

                ldr     r0, =str_height
                ldr     r1, =HEIGHT
                bl      afficher_entier

                ldr     r0, =str_header
                mov     r1, #0
                bl      afficher_chaine

                @ Boucle principale
loop_line:
                cmp     r5, r6              @ Compare remaining avec LINE_LENGTH
                movlt   r7, r5              @ Si <, prendre remaining
                movge   r7, r6              @ Sinon prendre LINE_LENGTH
                mov     r8, #0              @ Compteur de colonne

loop_byte:
                @ Affiche la valeur hexa
                ldrb    r0, [r4]           @ Charge l'octet
                ldr     r1, =str_hex
                bl      afficher_entier

                @ Gestion de la virgule
                sub     r1, r7, #1          @ count-1
                cmp     r8, r1              @ Dernier élément de la ligne?
                ldrlt   r0, =str_comma      @ Si non, affiche virgule
                ldrge   r0, =str_space      @ Sinon espace
                cmp     r5, r6              @ Vérifie si dernière ligne
                ldrgt   r0, =str_comma      @ Si pas dernière ligne, virgule
                mov     r1, #0
                bl      afficher_chaine

                @ Incrémentations
                add     r4, r4, #1          @ Prochain octet
                add     r8, r8, #1          @ Incrémente compteur colonne
                subs    r7, r7, #1          @ Décrémente compteur ligne
                bne     loop_byte

                @ Nouvelle ligne
                ldr     r0, =str_newline
                mov     r1, #0
                bl      afficher_chaine

                @ Vérifie fin
                subs    r5, r5, r6          @ Décrémente remaining
                bgt     loop_line           @ Continue si reste des octets

                @ Affiche le footer
                ldr     r0, =str_footer
                mov     r1, #0
                bl      afficher_chaine

                pop     {r4-r8, pc}         @ Retour

                .data
str_width:      .asciz  "\n#define width %d\n"
str_height:     .asciz  "#define height %d\n\n"
str_header:     .asciz  "static unsigned char bits[] = {\n"
str_hex:        .asciz  "0x%02x"
str_comma:      .asciz  ", "
str_space:      .asciz  ""
str_newline:    .asciz  "\n"
str_footer:     .asciz  "};\n"

#endif   // C_AFFICHER_CONTENU