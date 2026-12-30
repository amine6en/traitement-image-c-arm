@ Importation des constantes symboliques WIDTH, HEIGHT, BYTES, BYTES_PER_LINE
#include "image_bits_include.h"

.text

@ r0 : parametre octet

#ifndef C_NEG_OCTET
.global neg_octet

neg_octet:
    mvn r0, r0          @ Inverse tous les bits de l'octet (NEG logique)
    bx lr               @ Retour de fonction

#endif // C_NEG_OCTET

#ifndef C_NEG_IMAGE
.global neg_image
@ r0 : parametre reçu image

neg_image:
    push {r4-r5, lr}    @ Sauvegarde des registres
    mov r4, r0          @ Sauvegarde de l'adresse de l'image
    ldr r5, adr_bytes   @ Charge le nombre total d'octets
    
    neg_loop:
        ldrb r0, [r4]   @ Charge un octet de l'image
        bl neg_octet     @ Appelle neg_octet pour inverser l'octet
        strb r0, [r4], #1 @ Stocke l'octet inversé et incrémente l'adresse
        subs r5, r5, #1  @ Décrémente le compteur
        bne neg_loop     @ Continue tant qu'il reste des octets
    
    pop {r4-r5, pc}     @ Restaure les registres et retour

adr_bytes:  .word BYTES
#endif // C_NEG_IMAGE