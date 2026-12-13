.pragma library

// Logical pixels before the board is scaled to its available space.
const width = 600
const height = 280
const tallHeight = 320
const gap = 24

function cardHeight(index) {
    return index < 2 ? tallHeight : height
}
