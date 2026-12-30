# Traitement d'images bitmap en C et assembleur ARM

Transformation d'une image au format `.bm`
(noir et blanc) avec des programmes en C et en assembleur ARM.

## Fonctionnalités

| Option | Transformation                          |
|--------|-----------------------------------------|
| `n`    | Négatif                                 |
| `v`    | Symétrie par rapport à l'axe vertical   |
| `h`    | Symétrie par rapport à l'axe horizontal |

Les options se combinent, par exemple `nv` ou `hv`.

## Prérequis
- Compilateur croisé `arm-eabi-gcc` et `make`
- Simulateur ARM `arm-eabi-run`
- Une image `image_test.bm` dont la largeur est un multiple de 8

Adaptez les chemins `CC` et `AS` du `Makefile` à votre installation.

## Utilisation
```bash
make clean
make
arm-eabi-run transformer nv
```
Le résultat est écrit dans `resultat.bm`.

## État du projet
La partie assembleur est en cours. Le négatif et les symétries
utilisent actuellement les versions C.

## Crédits
Une partie du code C a été fournie par Philippe Waille (UGA).
