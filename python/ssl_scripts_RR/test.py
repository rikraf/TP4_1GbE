import sys
sys.path.insert(1,'./common')
import matplotlib.pyplot as plt
import numpy as np
import math
import time
import api as api
import dacs as dacs
import struct
import matrix as mat
import random
from mpl_toolkits.axes_grid1 import make_axes_locatable
import matplotlib.colors as colors
from matplotlib.ticker import MultipleLocator
import matplotlib.colors as colors
#import stream
import queue
from scipy import optimize
import conf_timepix4 as conf_tpix4
import vcu128



if __name__ == '__main__':

    print(f"Arguments count: {len(sys.argv)}")
    fbase=False
    for i, arg in enumerate(sys.argv):
        # print(f"Argument {i:>6}: {arg}")
        if i==1:
            fbase = str(arg)

    ARRAY_SIZE_X=448
    ARRAY_SIZE_Y=512
    NO_OF_PIXELS = 512 * 448
    toa_neg_map=np.zeros(shape=(ARRAY_SIZE_X,ARRAY_SIZE_Y), dtype='int')
    fig, axs = plt.subplots(1, 1, figsize = (10,10))
    bc = axs.imshow(np.flip(np.rot90(toa_neg_map),0), cmap=plt.cm.bone_r, origin='lower',vmin=0,vmax=5)
    plt.show()
    exit()
