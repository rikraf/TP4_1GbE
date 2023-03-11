import numpy as np

ARRAY_SIZE_X=448
ARRAY_SIZE_Y=512
NO_OF_PIXELS = 512 * 448

mask=np.zeros(shape=(ARRAY_SIZE_X,ARRAY_SIZE_Y), dtype=np.uint8)
for X in range(0,ARRAY_SIZE_X,1):
    for Y in range(0,ARRAY_SIZE_Y,1):
        mask[X][Y]=1

fbase='./results/'
np.savetxt(fbase + 'eq_mask.dat', mask.astype(int), fmt='%i')
