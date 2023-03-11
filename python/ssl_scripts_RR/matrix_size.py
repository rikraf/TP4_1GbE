<<<<<<< HEAD
import numpy as np
import sys
sys.path.insert(1,'./common')

ARRAY_SIZE_X=448
ARRAY_SIZE_Y=512
NO_OF_PIXELS = 512 * 448

def pixel_conf(dac_bits=0x0, power_enable=1, tp_enable=0, mask_bit=0):
    conf = dac_bits & 0x1F
    conf |= power_enable<<5 &0x20
    conf |= tp_enable<<6 &0x40
    conf |= mask_bit<<7 &0x80
    return conf

def addr_ColRow_to_EoCSpPix(Col=0, Row=0):
    EoC=(int)(Col/2)
    Sp=(int)(Row%256/16)
    Pix=Row%4 +(int)(Row%16/4)*8 +(Col%2)*4
    Top=(int)(Row/256)
    if Top:
        Sp=Sp
        Pix=31-Pix
    else:
        Sp=15-Sp
        Pix=Pix
    return [-Top+1, EoC, Sp, Pix]

equal=np.zeros(shape=(ARRAY_SIZE_X,ARRAY_SIZE_Y), dtype=np.uint8)
mask=np.zeros(shape=(ARRAY_SIZE_X,ARRAY_SIZE_Y), dtype=np.uint8)
pixelConfig = np.zeros(shape=(2,224,16,32), dtype=np.uint8)

for X in range(0,ARRAY_SIZE_X,1):
    for Y in range(0,ARRAY_SIZE_Y,1):
        addr=addr_ColRow_to_EoCSpPix(Col=X, Row=Y)
        # if Y<9 or Y>(511-9) or (Y>(255-7) and Y<(256+6)) or (X>=221 and X<=227) or X==0 or X==447: # or X==0:
        #     pixelConfig[addr[0]][addr[1]][addr[2]][addr[3]]=api.pixel_conf(dac_bits=equal[X][Y], power_enable=not(mask[X][Y]), tp_enable=0, mask_bit=1)
        # else:
        pixelConfig[addr[0]][addr[1]][addr[2]][addr[3]]=pixel_conf(dac_bits=equal[X][Y], power_enable=not(mask[X][Y]), tp_enable=0, mask_bit=mask[X][Y])

#        tpx4Service.ConfigPixels(rpc.Tpx4PixelConfig(idx = 0, config=pixelConfig.tobytes()))
config=pixelConfig.tobytes()
#print(len(config.encode("utf-8")))
print(len(config))
exit()
=======
import numpy as np
import sys
sys.path.insert(1,'./common')

ARRAY_SIZE_X=448
ARRAY_SIZE_Y=512
NO_OF_PIXELS = 512 * 448

def pixel_conf(dac_bits=0x0, power_enable=1, tp_enable=0, mask_bit=0):
    conf = dac_bits & 0x1F
    conf |= power_enable<<5 &0x20
    conf |= tp_enable<<6 &0x40
    conf |= mask_bit<<7 &0x80
    return conf

def addr_ColRow_to_EoCSpPix(Col=0, Row=0):
    EoC=(int)(Col/2)
    Sp=(int)(Row%256/16)
    Pix=Row%4 +(int)(Row%16/4)*8 +(Col%2)*4
    Top=(int)(Row/256)
    if Top:
        Sp=Sp
        Pix=31-Pix
    else:
        Sp=15-Sp
        Pix=Pix
    return [-Top+1, EoC, Sp, Pix]

equal=np.zeros(shape=(ARRAY_SIZE_X,ARRAY_SIZE_Y), dtype=np.uint8)
mask=np.zeros(shape=(ARRAY_SIZE_X,ARRAY_SIZE_Y), dtype=np.uint8)
pixelConfig = np.zeros(shape=(2,224,16,32), dtype=np.uint8)

for X in range(0,ARRAY_SIZE_X,1):
    for Y in range(0,ARRAY_SIZE_Y,1):
        addr=addr_ColRow_to_EoCSpPix(Col=X, Row=Y)
        # if Y<9 or Y>(511-9) or (Y>(255-7) and Y<(256+6)) or (X>=221 and X<=227) or X==0 or X==447: # or X==0:
        #     pixelConfig[addr[0]][addr[1]][addr[2]][addr[3]]=api.pixel_conf(dac_bits=equal[X][Y], power_enable=not(mask[X][Y]), tp_enable=0, mask_bit=1)
        # else:
        pixelConfig[addr[0]][addr[1]][addr[2]][addr[3]]=pixel_conf(dac_bits=equal[X][Y], power_enable=not(mask[X][Y]), tp_enable=0, mask_bit=mask[X][Y])

#        tpx4Service.ConfigPixels(rpc.Tpx4PixelConfig(idx = 0, config=pixelConfig.tobytes()))
config=pixelConfig.tobytes()
#print(len(config.encode("utf-8")))
print(len(config))
exit()
>>>>>>> d0109baad607c1bf704df618296720805a1ff865
