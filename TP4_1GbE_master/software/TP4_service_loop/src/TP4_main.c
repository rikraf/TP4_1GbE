#include <stdio.h>
#include "xparameters.h"
#include "netif/xadapter.h"
#include "platform.h"
#include "platform_config.h"
#include "lwipopts.h"
#include "xil_printf.h"
#include "sleep.h"
#include "lwip/priv/tcp_priv.h"
#include "lwip/init.h"
#include "lwip/inet.h"
#include "lwip/udp.h"
#include "xaxiethernet.h"
#include "xil_cache.h"
#include "netif/xaxiemacif.h"
#include "xiic_l.h"
#include "xsysmon_hw.h"

#define ENABLE_RESEND
//#define PRINT_PKT_MSG
#define UDP_CMD_PORT 5001
#define UDP_SCI_PORT 5001
#define UDP_HK_PORT 5002

// Peripheral addresses
#define CMD_OUT_ADDR     XPAR_TIMEPIX4_COMMAND_OUT_0_BASEADDR
#define SEND_CMD_ADDR    XPAR_TIMEPIX4_COMMAND_OUT_0_BASEADDR+0xC
#define SC_IN_ADDR       XPAR_TIMEPIX4_SC_IN_AXI_0_BASEADDR
#define RESET_SYNC_ADDR  XPAR_TIMEPIX_GPIO_AXI_0_BASEADDR
//#define SHUTTER_ADDR     XPAR_TIMEPIX_SHUTTER_V1_0_0_BASEADDR
#define SHUTTER_ADDR     XPAR_TIMEPIX_GPIO_AXI_0_BASEADDR+0xc
#define IIC_DEVICE_ID	   XPAR_IIC_0_DEVICE_ID
#define IIC_BASE_ADDRESS XPAR_IIC_0_BASEADDR

#define UDP_SEND_BUFSIZE 1440
static u8 send_buf[UDP_SEND_BUFSIZE];

/* defined by each RAW mode application */
void tcp_fasttmr(void);
void tcp_slowtmr(void);

void empty_fifo(void);
void Write_GPIO1(u32 mask, u32 value);
int check_wresponse(int cmd);
static void send_ok(u16 ser_no);
static void udp_hk_packet_send(int len);
void SendTemps(void);
void SetIICMux(u16 val);


//These timers are used for TCP
extern volatile int TcpFastTmrFlag;
extern volatile int TcpSlowTmrFlag;

#define GPIO1_GTY_RES 1
#define GPIO1_SM_RESET 4
#define GPIO1_POLARITY 2
#define GPIO1_PASS_CC 8
#define GPIO1_SUP_TOP 0x10
#define GPIO1_SUP_BOT 0x20

#define MAX_SCI_BUF_BYTES 8*120
#define MIN_UDP_PAYLOAD 24

#define HK_INT 4
#define TEMPSENSOR1 0x48

#define DELAY_B4_FF_CLEAR 5000
//Increment when packet received
u32 recvd_pkt_number = 0;

u32 elapsed_time = 0;

int last_cmd_pkt_ser_no = -1;

//** Generic data structure used for all lwIP network interfaces, contains IP addr, mask, gateway, ...
static struct netif my_netif;
//A pointer to (?) that structure
struct netif *my_netif_ptr;

//A packet buffer for whatever data we send out
struct pbuf *sci_pbuf;
struct pbuf *cmd_pbuf;
char * payload_ptr;

//The udp protocol control block for sending and receiving commands/housekeeping
struct udp_pcb *cmd_pcb;
//The udp protocol control block for sending science data
struct udp_pcb *sci_pcb;
//The udp protocol control block for sending housekeeping data
struct udp_pcb *hk_pcb;

//IPv4 addresses
struct ip4_addr ipaddr, netmask, gw;
struct ip4_addr host_ipaddr;

//Function Prototypes
void print_ip(char *msg, struct ip4_addr *ip);
void print_ip_settings(struct ip4_addr *ip, struct ip4_addr *mask, struct ip4_addr *gw);
//Called when a packet received by GbEMAC
void recv_callback(void *arg, struct udp_pcb *tpcb, struct pbuf *p, struct ip4_addr *addr, u16_t port);


u8 udp_received = 0;
u16 max_xmit_interval_timer = 0;
u16 hk_interval_timer = 0;
#define MAX_XMIT_INT 8

u32 Status;
volatile int delay;

u8 ascii_to_val(char hex_digit);
int read_response(int cmd, int words);

volatile int delay;
//A pointer to  a character in the RecvBuffer
s8 RxBufPtr = 0;

u32 GPIO1_reg = 0;

XLlFifo ScienceFifo;
u8 science_enable = 0;

u8 Temp1[2];
u8 Temp2[2];
u8 Temp3[2];
u8 Temp4[2];
u8 i2c_mux[2];
u8 i2c_mux_rd[2];
u8 iic_temp_cmd[1] = {0x00};
u8 iic_conf_cmd[1] = {0x01};
u8 iic_tlow_cmd[2] = {0x02};
u8 iic_thi_cmd[3] = {0x03};

u16 read_resp_errors = 0;
u16 write_resp_errors = 0;
u32 test;
//u32 loop_count = 0;
int main ()
{
	xil_printf("\n\r****************TP4 service loop********* ***********\n\r");
   Xil_ICacheEnable();
   Xil_DCacheEnable();
   u8  i2c_control_val=1;    // address of FMC bus

	/* the mac address of the board. this should be unique per board */
	unsigned char mac_ethernet_address[] = {
		0x00, 0x0a, 0x35, 0x00, 0x01, 0x03 };
	my_netif_ptr = &my_netif;
	init_platform();

	lwip_init();

	  /* Set I2C MUX to point to FMC connector */
	//i2c_control_valshould be a pointer, not a u8....
	//XIic_Send(IIC_BASE_ADDRESS, 0x76, i2c_control_val, 1, XIIC_STOP);
	SetIICMux(1);

	/* initialize IP addresses to be used */
	IP4_ADDR(&ipaddr,  192, 168,   1, 10);
	IP4_ADDR(&netmask, 255, 255, 255,  0);
	IP4_ADDR(&gw,      192, 168,   1,  1);
	IP4_ADDR(&host_ipaddr,      192, 168,   1,  100);
	xil_printf("mac_address = %x %x %x %x %x %x\r\n",mac_ethernet_address[0],mac_ethernet_address[1],mac_ethernet_address[2],
			                                         mac_ethernet_address[3],mac_ethernet_address[4],mac_ethernet_address[5]);
	if (!xemac_add(my_netif_ptr, &ipaddr, &netmask,
						&gw, mac_ethernet_address,
						XPAR_AXI_ETHERNET_0_BASEADDR)) {
		xil_printf("Error adding N/W interface\n\r");
		return -1;
	}
/*
	struct xemac_s *xemac = (struct xemac_s *)(my_netif_ptr->state);
	xaxiemacif_s *xemacs = (xaxiemacif_s *)(xemac->state);
	XAxiEthernet *xemacp = &xemacs->axi_ethernet;

//eth_link_detect(struct netif *netif)

	u16 speed = XAxiEthernet_GetOperatingSpeed(xemacp);
	if (speed != 1000)
		{
			xil_printf("Speed detected %d Mbs, restarting\n", speed);
			if (!xemac_add(my_netif_ptr, &ipaddr, &netmask,
								&gw, mac_ethernet_address,
								XPAR_AXI_ETHERNET_0_BASEADDR)) {
				xil_printf("Error adding N/W interface\n\r");
				return -1;
			}
		}
		*/

	netif_set_default(my_netif_ptr);

	/* specify that the network if is up */
	netif_set_up(my_netif_ptr);

	print_ip_settings(&ipaddr, &netmask, &gw);

	err_t err;

	/* create a udp socket for the command data */
	cmd_pcb = udp_new();
	if (!cmd_pcb) {
		xil_printf("Error creating PCB. Out of Memory\r\n");
		return -1;
	}
	/* bind to local address- we'll receive commands on this one */
	if ((err = udp_bind(cmd_pcb, &ipaddr, UDP_CMD_PORT)) != ERR_OK) {
		xil_printf("error on udp_bind: %x\n\r", err);
	}
	/* connect to remote address-  */
	if ((err = udp_connect(cmd_pcb, &host_ipaddr, UDP_CMD_PORT)) != ERR_OK) {
		xil_printf("error on udp_connect: %x\n\r", err);
	}

	/* create a udp socket for the science data */
	sci_pcb = udp_new();
	/* connect to remote address-  */
	if ((err = udp_connect(sci_pcb, &host_ipaddr, UDP_SCI_PORT)) != ERR_OK) {
		xil_printf("error on udp_connect: %x\n\r", err);
	}

	/* create a udp socket for the housekeeping data */
	hk_pcb = udp_new();
	/* connect to remote address-  */
	if ((err = udp_connect(hk_pcb, &host_ipaddr, UDP_HK_PORT)) != ERR_OK) {
		xil_printf("error on udp_connect: %x\n\r", err);
	}

	//register the receive data callback
	udp_recv(cmd_pcb, (udp_recv_fn)recv_callback, NULL);

	//Suppress data from the bottom of the ASIC
	//Write_GPIO1(GPIO1_SUP_BOT, 1);

	//Assert the Polarity bit  to invert the Rx data
	Write_GPIO1(GPIO1_POLARITY, 1);
	//De-assert the Pass Control Chars control
	Write_GPIO1(GPIO1_PASS_CC, 0);


   // De-assert both resets
   //    bit 0 is the (-true) reset to slow control out and in modules
   //    bit 1 is the (-true) reset to the ASIC
	Xil_Out32(RESET_SYNC_ADDR, 3);

	//Reset the SimpleRx State Machine
	Write_GPIO1(GPIO1_GTY_RES, 1);
	Write_GPIO1(GPIO1_GTY_RES, 0);



	//Set up the Science Fifo for reception of 64b packets from the ASIC
	XLlFifo_Config *Config;
	/* Initialize the Device Configuration Interface driver */
	Config = XLlFfio_LookupConfig(XPAR_AXI_FIFO_MM_S_0_DEVICE_ID);
	if (!Config) {
		xil_printf("No config found for %d\r\n", XPAR_AXI_FIFO_MM_S_0_DEVICE_ID);
		return XST_FAILURE;
	}
	Status = XLlFifo_CfgInitialize(&ScienceFifo, Config, Config->BaseAddress);
	if (Status != XST_SUCCESS) {
		xil_printf("Initialization failed\n\r");
		return Status;
	}
	//Assert the ASIC reset (-true) while resetting the Science FIFO
	Xil_Out32(RESET_SYNC_ADDR, 1);
	//Reset the FIFO
	XLlFifo_Reset(&ScienceFifo);
	//Wait for reset complete- test RRC bit in ISR
	while (((XLlFifo_Status(&ScienceFifo)) & 0x800000) == 0);
	//Clear the interrupts
	XLlFifo_IntClear(&ScienceFifo, 0xffffffff);
	//De-assert the ASIC reset
	Xil_Out32(RESET_SYNC_ADDR, 3);

	u32 len = XLlFifo_Status(&ScienceFifo);
	xil_printf("Science Fifo ISR %x \n\r", len);



	/* now enable interrupts */
	platform_enable_interrupts();

	u32 val;
	u8 runt = 0;
	while(1)
	{
			//This needs to be called periodically
			xemacif_input(my_netif_ptr);
			//if ((loop_count & 0xffff)==0xffff) xil_printf("Loopcount %d \n\r", loop_count);
			//loop_count++;

			//We don't use the timer, but could
			if (TcpFastTmrFlag)
			{
				//This gets called about every 250ms
				TcpFastTmrFlag = 0;
				elapsed_time++;
				max_xmit_interval_timer++;
				hk_interval_timer++;
			}

	if (udp_received == 1)
		{

		udp_received = 0;
		}
	if (max_xmit_interval_timer >= HK_INT)
	{
		max_xmit_interval_timer= 0;
		SendTemps();
	}
	if (science_enable)
		{
		len = (XLlFifo_RxGetLen(&ScienceFifo) & 0x7fffffff);
		if ((len> MAX_SCI_BUF_BYTES) || (max_xmit_interval_timer >= MAX_XMIT_INT))
				{
					max_xmit_interval_timer = 0;
					if (len> MAX_SCI_BUF_BYTES) len = MAX_SCI_BUF_BYTES;
					if (len < MIN_UDP_PAYLOAD) runt = 1;
					if (runt == 0)
					{
						sci_pbuf = pbuf_alloc(PBUF_TRANSPORT, len+1, PBUF_RAM);
						u8* pbuf_ptr = (u8*) sci_pbuf->payload;
						*pbuf_ptr = 0x77;
#ifdef PRINT_PKT_MSG
					xil_printf("Got %d words\n\r", len);
#endif
					XLlFifo_Read(&ScienceFifo,pbuf_ptr+1,len);
					}
					else
					{
						sci_pbuf = pbuf_alloc(PBUF_TRANSPORT, MIN_UDP_PAYLOAD+1, PBUF_RAM);
						u8* pbuf_ptr = (u8*) sci_pbuf->payload;
						*(pbuf_ptr++) = 0x77;
						for (test = 0; test < MIN_UDP_PAYLOAD; test++) *(pbuf_ptr++) = 0x00;
						runt = 0;
					}
					udp_send(sci_pcb, sci_pbuf);
					pbuf_free(sci_pbuf);
#ifdef PRINT_PKT_MSG
					val = XLlFifo_Status(&ScienceFifo);
					xil_printf("Science Fifo ISR %x \n\r", val);
#endif
					len = (XLlFifo_RxGetLen(&ScienceFifo) & 0x7fffffff);
			}
		}

	}
}


u8 ascii_to_val(char hex_digit)
{
	u8 value = 0;
	if ((hex_digit >= 0x30) && (hex_digit <= 0x39)) value = hex_digit - 0x30;
	if ((hex_digit == 'a') || (hex_digit == 'A')) value = 10;
	if ((hex_digit == 'b') || (hex_digit == 'B')) value = 11;
	if ((hex_digit == 'c') || (hex_digit == 'C')) value = 12;
	if ((hex_digit == 'd') || (hex_digit == 'D')) value = 13;
	if ((hex_digit == 'e') || (hex_digit == 'E')) value = 14;
	if ((hex_digit == 'f') || (hex_digit == 'F')) value = 15;
	return value;
}


void print_ip_settings(ip_addr_t *ip, ip_addr_t *mask, ip_addr_t *gw)
{
	print_ip("Board IP:       ", ip);
	print_ip("Netmask :       ", mask);
	print_ip("Gateway :       ", gw);
}

void
print_ip(char *msg, struct ip4_addr *ip)
{
	print(msg);
	xil_printf("%d.%d.%d.%d\n\r", ip4_addr1(ip), ip4_addr2(ip),
			ip4_addr3(ip), ip4_addr4(ip));
}

void
recv_callback(void *arg, struct udp_pcb *tpcb,
                               struct pbuf *p, struct ip4_addr *addr, u16_t port)
{

		//This is called by the TEMAC interrupt when a UDP packet for us is received
	u8 *cmdp;
	cmdp = (u8 *) (p->payload);
#ifdef PRINT_PKT_MSG
		xil_printf("Got one, packet number %d command_byte %x \n\r", recvd_pkt_number++, *cmdp);
#endif
/*
		if (recvd_pkt_number>400)
			{
			delay = 2;
			}
*/
		u32 buf;
		int ser_no;
		int i;
		int word;
		int bcnt;
		int cmd;
		int words;
		//Set flag for main routine
		udp_received = 1;
		volatile int delay;
		switch(cmdp[0]) {
	    case 0x5 :       // reset
	    // Pulse ASIC reset
	    //  bit 0 is the (-true) reset to the slow control
	    //  bit 1 is the (-true) reset to the ASIC
	    	Xil_Out32(RESET_SYNC_ADDR, 0);
	        xil_printf("\n\rResetting Timepix\n\r");
	        for (delay = 0; delay < 1000; delay++);
	        Xil_Out32(RESET_SYNC_ADDR, 3);
	        write_resp_errors = 0;
	        read_resp_errors = 0;
	        empty_fifo();
	        last_cmd_pkt_ser_no = 0;
	        break;
	    case 0x6 :       // reset
	    	//Pulse the block SM reset
	    	Write_GPIO1(GPIO1_SM_RESET, 1);
	        for (delay = 0; delay < 10; delay++);
	    	Write_GPIO1(GPIO1_SM_RESET, 0);
	    	break;
	    case 0x7 :       // enable or disable science
	    	if (cmdp[1] == 1)
	    	{
	    		//Reset the FPGA FIFO
	    		XLlFifo_Reset(&ScienceFifo);
	    		//Wait for reset complete- test RRC bit in ISR
	    		while (((XLlFifo_Status(&ScienceFifo)) & 0x800000) == 0);
	    		//Clear the interrupts
	    		XLlFifo_IntClear(&ScienceFifo, 0xffffffff);
	    		science_enable = 1;
	    		xil_printf("Science Packets On\n\r");
	    	}
	    	else
	    	{
	    		(science_enable = 0);
	    		xil_printf("Science Packets Off\n\r");
	    	}
	    	xil_printf("Read Response Errors %d\n\r", read_resp_errors);
	    	xil_printf("Write Response Errors %d\n\r", write_resp_errors);
	    	break;
	    case 0x8 :       // set or reset the receiver
	    	Write_GPIO1(GPIO1_GTY_RES, (u32)cmdp[1]);
	    	break;
	    case 0x9 :       // reset the science FIFO
	    	//Send FIFO reset command
	    	XLlFifo_Reset(&ScienceFifo);
	    	//Wait for reset complete- test RRC bit in ISR
	    	while (((XLlFifo_Status(&ScienceFifo)) & 0x800000) == 0);
	    	//Clear the interrupts
	    	XLlFifo_IntClear(&ScienceFifo, 0xffffffff);
	    	//Wait a bit and do it again, to get data out of the CC FIFO
	    	for (delay = 0; delay < 10000; delay ++);
	    	//Send FIFO reset command
	    	XLlFifo_Reset(&ScienceFifo);
	    	//Wait for reset complete- test RRC bit in ISR
	    	while (((XLlFifo_Status(&ScienceFifo)) & 0x800000) == 0);
	    	//Clear the interrupts
	    	XLlFifo_IntClear(&ScienceFifo, 0xffffffff);

	    	break;
	    case 0x16:        //Single Timepix write command
	      // Commands come in with hex encoding
	      // AA 00 00 80 71 FF FF   - write 0xFFFF to register 0x8071
#ifdef PRINT_PKT_MSG
	      xil_printf("WR ");
#endif
	      u16 reg_addr = (cmdp[4]<<8) + cmdp[5];
	      i = 1;
	      while (i < p->len) {
		    if (i == 1)
		    {
				word = cmdp[1] << 24;
        		ser_no = cmdp[2] + (cmdp[3]<<8);
				word |= cmdp[4];
		    }
	        else
	        {
				word = cmdp[i] << 24;
				word |= cmdp[i+1] << 16;
				word |= cmdp[i+2] << 8;
				word |= cmdp[i+3];
	        }
#ifdef PRINT_PKT_MSG
	        if (i < 8) xil_printf("%08x ", word);
#endif
	        Xil_Out32(CMD_OUT_ADDR,word);
		      //if ((reg_addr == 0xa00c) || (reg_addr == 0xa00b))
		    	//  xil_printf("%08x %08x\n\r",reg_addr, word);
	        i += 4;
	      }
	      //xil_printf("Ser_no = %d \n\r", ser_no);
	      if ((ser_no != last_cmd_pkt_ser_no + 1) && (last_cmd_pkt_ser_no != 0))
	    	  xil_printf("Error, skipped %d packets\n\r", ser_no - last_cmd_pkt_ser_no - 1);
	      last_cmd_pkt_ser_no = ser_no;
	      Xil_Out32(SEND_CMD_ADDR,0);     // a write here sends the command
	      //Make this blocking, by waiting a time proportional to the
	      //  command length.  Commands are 5 bytes + the payload length.
	      //  At 40MHz, a byte takes 200ns.  So we'd like to wait something like
	      //  .2*(5+4*len)us.  Maybe 2 clocks per count, = 20ns.
	      //  So count to (1*.8len)*50 = 50 +40*len
	      u32 wait_time = 50+40*(p->len);
	      for (delay = 0; delay < wait_time; delay++);
#ifdef ENABLE_RESEND
	      cmd = cmdp[4] << 8 | cmdp[5];   // build 16 bit command from bytes 4 and 5
	       if (check_wresponse(cmd))
	       {
	          xil_printf("Error getting response for command %x\n", cmd);
	          write_resp_errors++;
	       }
	        else {
	  //        xil_printf("Success %x\n", cmd);
	          send_ok(ser_no);
	        }

#endif
#ifdef PRINT_PKT_MSG
	      xil_printf("\n\r");
#endif
	      break;
	    case 0x17:        //Single Timepix read command
	      // Commands come in with hex encoding
	      // AA 00 01 80 71 FF FF   - read 0xFFFF to register 0x8071
#ifdef PRINT_PKT_MSG
	      xil_printf("RD ");
#endif
	      //Put in some delay before clearing FIFO, bc a previous write response may still be
	      //  coming in.  Don't understand why this has to be so long.
	      for (delay = 0; delay < DELAY_B4_FF_CLEAR; delay++);
	      //Get rid of old stuff in FIFO
		  empty_fifo();
	      i = 2;
	      while (i < p->len) {
	        word = cmdp[i] << 24;
	        word |= cmdp[i+1] << 16;
	        word |= cmdp[i+2] << 8;
	        word |= cmdp[i+3];
#ifdef PRINT_PKT_MSG
	        if (i < 8) xil_printf("%08x ", word);
#endif
	        Xil_Out32(CMD_OUT_ADDR,word);
	        i += 4;
	      }
	      Xil_Out32(SEND_CMD_ADDR,0);     // a write here sends the command
	      //Make this blocking, by waiting a time proportional to the
	      //  command length.  Commands are 5 bytes + the payload length.
	      //  At 40MHz, a byte takes 200ns.  So we'd like to wait something like
	      //  .2*(5+4*len)us.  Maybe 2 clocks per count, = 20ns.
	      //  So count to (1*.8len)*50 = 50 +40*len
	      wait_time = 50+40*(p->len);
	      for (delay = 0; delay < wait_time; delay++);
#ifdef PRINT_PKT_MSG
	      xil_printf("\n\r");               // do some delay, then check what respose we got
#endif
	      cmd = cmdp[5] << 8 | cmdp[6];   // build 16 bit command from bytes 5 and 6
	      words = cmdp[1];                // number of words to expect in response
          //check response
	      i = read_response(cmd,words);
	      if (i){
	          xil_printf("\n\rError getting response for readback %x %d\n\r", cmd, i);
	      	  read_resp_errors++;
	      }
	     break;
/*	    case 0x20:        // Read four temp sensors
	    	u8 which_temp;
	    	for (which_temp = 0; which_temp < 4; which_temp++)
	    	{
	    		bcnt = XIic_Send(IIC_BASE_ADDRESS, TEMPSENSOR1 + which_temp, iic_temp_cmd, 1, XIIC_STOP);
	    		//xil_printf("Reading temperature 1\n");
	    		if (XIic_WaitBusFree(IIC_BASE_ADDRESS) != XST_SUCCESS) {
	    			xil_printf("Error waiting for bus!\n");
	    			break;
	    			}
	    		bcnt = XIic_Recv(IIC_BASE_ADDRESS, TEMPSENSOR1 + which_temp, send_buf + 2*which_temp, 2, XIIC_STOP);
	    		//xil_printf("%d %d \n\r", send_buf[2*which_temp],send_buf[2*which_temp+1]);
	    		//xil_printf("Temp%d %d \n\r", which_temp, ((send_buf[2*which_temp])<<4) + ((send_buf[2*which_temp+1])>>4));
	    		if (XIic_WaitBusFree(IIC_BASE_ADDRESS) != XST_SUCCESS) {
	    			xil_printf("Error waiting for bus 2!\n");
	    			break;
	    		}
	    	}
	    	udp_hk_packet_send(20);
	    	break;
*/
	    case 0x24:        // Read i2c MUX
	      bcnt = XIic_Recv(IIC_BASE_ADDRESS, 0x76, i2c_mux_rd, 1, XIIC_STOP);
	      if (XIic_WaitBusFree(IIC_BASE_ADDRESS) != XST_SUCCESS) {
	        xil_printf("Error waiting for bus!\n");
	        break;
	      }
	      xil_printf("MUX readback: %x\n",*i2c_mux_rd);
	      break;
	    case 0x25:        // Write i2c MUX
	      SetIICMux(1);

/*
	      i2c_mux[0] = 1;
	      if (XIic_WaitBusFree(IIC_BASE_ADDRESS) != XST_SUCCESS) {
	        xil_printf("Error waiting for bus!\n");
	        break;
	      }
	      bcnt = XIic_Send(IIC_BASE_ADDRESS, 0x76, i2c_mux, 1, XIIC_STOP);
	      if (XIic_WaitBusFree(IIC_BASE_ADDRESS) != XST_SUCCESS) {
	        xil_printf("Error waiting for bus 2!\n");
	        break;
	      }
	      xil_printf("MUX write: %x\n",*i2c_mux);
	      break;
*/
	    case 0x30:       // open shutter
	      Xil_Out32(SHUTTER_ADDR, 1);
	      xil_printf("Opening Shutter\n\r");
	      break;
	    case 0x31:       // close shutter
	      Xil_Out32(SHUTTER_ADDR, 0);
	      xil_printf("Closing Shutter\n\r");
	      break;

		}
		pbuf_free(p);

		return;
}

void empty_fifo()
{
  int fifo_empty;
  u32 buf;

  fifo_empty = Xil_In32(SC_IN_ADDR+4) & 1;    // The LSB is the command response FIFO Empty flag
  while (!fifo_empty) {
    buf = Xil_In32(SC_IN_ADDR);
    fifo_empty = Xil_In32(SC_IN_ADDR+4) & 1;  // The LSB is the command response FIFO Empty flag
  }
}

//Set or clear one or more bits in the GPIO1 register
//mask has a contiguous set of 1s; value is right-aligned (bit 0 is lsb)

void Write_GPIO1(u32 mask, u32 value)
{
	//clear the bits
	GPIO1_reg = GPIO1_reg & ~mask;
	//shift the value to line up with the cleared bits
	u8 i;
	for (i = 0; i < 32; i++)
	{
		if ((mask & 0x01) != 0x01)
		{
			mask=mask>>1;
			value=value<<1;
		}
		else break;
	}
	GPIO1_reg = GPIO1_reg | value;
	Xil_Out32(XPAR_AXI_GPIO_1_BASEADDR, GPIO1_reg);
}
// Keep reading the SC_IN registers until a response comes in
// 00AA000000803000         - write of register 0x8030, 2 words
// 00AA00010080300000008000 - read of register, 3 words
// 00AA00010043000003901FC0 - read 0x4300, 3 words
// Register 4300: Status b'00': Payload b'03901FC0'
//
// Turns out the FIFO read count doesn't work as expected. As soon as a word is written
// to the FIFO, the value falls through to the output, and the count stays at 0.
// When a 2nd word is written, for some reason, the count still stays 0.
// Only after a 3rd word is written does the count go to 1.
//
// cmd is the command expected
// words is the size in 32 bit words of the register
int read_response(int cmd, int words)
{
  u32 fifo_count;
  u32 buf;
  char temp[9];
#define UDP_SEND_BUFSIZE 1440
  u8 send_buf[UDP_SEND_BUFSIZE];
  int i,j,k;
  int fifo_empty;
  int read;
  int cmd_resp;   // command response sent to Xilinx
  int expected;   // expected number of words in read read response value

  fifo_empty = Xil_In32(SC_IN_ADDR+4) & 1;    // The LSB is the command response FIFO Empty flag

  i=0;      // index into 32 bit values
  k=0;      // index into nibble counter
  send_buf[k++] = 0x88;                           // mark data as register readback
  do {
    fifo_count = Xil_In32(SC_IN_ADDR+8) & 0x7FF;  // The bottom 11 bits are the count of words
    i++;
    if (i > 0xFFFFFF) return 1;                   // Timeout after trying long enough
    //if (i > 0xFFFF) return 1;                   // Timeout after trying long enough
  } while (fifo_count < words);                   // If fifo has > 2 words on it, fifo_count=words-2

  // Read sync word
  buf =  Xil_In32(SC_IN_ADDR);
#ifdef PRINT_PKT_MSG
  xil_printf("Resp %x ", buf);
#endif
  sprintf(temp, "%08X", buf);
  for (j=0; j<8; j++) {
    send_buf[k++] = temp[j];
  }
  read = buf & 1;                   // read or write response
  // Read command word
  buf =  Xil_In32(SC_IN_ADDR);
#ifdef PRINT_PKT_MSG
  xil_printf("%x ", buf);
#endif
  sprintf(temp, "%08X", buf);
  for (j=0; j<8; j++) {
    send_buf[k++] = temp[j];
  }
  cmd_resp = buf >> 8;              // command being responded to
  if (cmd != cmd_resp) return 2;    // wrong command response
  if (!read) return 3;              // not a read

  // Finally, read in values from FIFO
  i=0;
  while (i < words) {
    buf = Xil_In32(SC_IN_ADDR);
#ifdef PRINT_PKT_MSG
    xil_printf("%x ", buf);
#endif
    sprintf(temp, "%08X", buf);
    for (j=0; j<8; j++) {
      send_buf[k++] = temp[j];
    }
    i++;                                  // number of words read out
  };
#ifdef PRINT_PKT_MSG
  xil_printf("\n\r");
#endif
//  xil_printf("Received register readback of %d words\n", i);
  send_buf[k++] = 0;
  //xil_printf("%s\n",send_buf);
  cmd_pbuf = pbuf_alloc(PBUF_TRANSPORT, k, PBUF_RAM);
  memcpy(cmd_pbuf->payload,send_buf,k);
  udp_send(cmd_pcb, cmd_pbuf);
  pbuf_free(cmd_pbuf);

  return 0;
}

int check_wresponse(int cmd)
{
  int i,j,k;
  int fifo_empty;
  int read;
  int cmd_resp;

  i=0;      // index into 32 bit values
  k=0;      // index into nibble counter

  do {
    fifo_empty = Xil_In32(SC_IN_ADDR+4) & 1;  // The LSB is the FIFO Empty flag
    i++;
    if (i > 0xFFFFFF) return 1;             // Timeout after trying long enough
  } while (fifo_empty);
  for (delay=0; delay<800; delay++) {}                  // wait for more data to come in
  i=0;
  read = Xil_In32(SC_IN_ADDR) & 1;        // read or write response
  do {
    fifo_empty = Xil_In32(SC_IN_ADDR+4) & 1;  // The LSB is the FIFO Empty flag
    i++;
    if (i > 0xFFFFFF) return 1;             // Timeout after trying long enough
  }
  while (fifo_empty);
  cmd_resp = Xil_In32(SC_IN_ADDR) >> 8;   // command being responded to
  if (read) {
    return 1;
  }
//  xil_printf("Received register readback for %x\n", cmd_resp);
  if (cmd_resp != cmd)
  {
	xil_printf("Write Resp Fail, cmd = %x resp = %x\n\r", cmd, cmd_resp);
    return 1;
  }
  else
    return 0;
}
static void send_ok(u16 ser_no)
{
  u8 send_buf[24];

  send_buf[0]=0x55;
  send_buf[1]=0;
  send_buf[2] = ser_no & 0xff;
  send_buf[3] = ser_no >>8;
  cmd_pbuf = pbuf_alloc(PBUF_TRANSPORT, 24, PBUF_RAM);
  memcpy(cmd_pbuf->payload,send_buf,24);
  err_t err = udp_send(cmd_pcb, cmd_pbuf);
  if (err != ERR_OK) xil_printf("Error %d", err);
  pbuf_free(cmd_pbuf);
}
static void udp_hk_packet_send(int len)
{
	  cmd_pbuf = pbuf_alloc(PBUF_TRANSPORT, len, PBUF_RAM);
	  memcpy(cmd_pbuf->payload,send_buf,len);
	  err_t err = udp_send(hk_pcb, cmd_pbuf);
	  if (err != ERR_OK) xil_printf("Error %d", err);
	  pbuf_free(cmd_pbuf);

}
void SendTemps(void)
{
	u8 which_temp;
	for (which_temp = 0; which_temp < 4; which_temp++)
	{
		XIic_Send(IIC_BASE_ADDRESS, TEMPSENSOR1 + which_temp, iic_temp_cmd, 1, XIIC_STOP);
		//xil_printf("Reading temperature 1\n");
		if (XIic_WaitBusFree(IIC_BASE_ADDRESS) != XST_SUCCESS) {
			xil_printf("Error waiting for bus!\n");
			break;
			}
		XIic_Recv(IIC_BASE_ADDRESS, TEMPSENSOR1 + which_temp, send_buf + 2*which_temp, 2, XIIC_STOP);
		//xil_printf("%d %d \n\r", send_buf[2*which_temp],send_buf[2*which_temp+1]);
		//xil_printf("Temp%d %d \n\r", which_temp, ((send_buf[2*which_temp])<<4) + ((send_buf[2*which_temp+1])>>4));
		if (XIic_WaitBusFree(IIC_BASE_ADDRESS) != XST_SUCCESS) {
			xil_printf("Error waiting for bus 2!\n");
			break;
		}
	}
	udp_hk_packet_send(20);
}

void SetIICMux(u16 val)
{
    i2c_mux[0] = val;
    if (XIic_WaitBusFree(IIC_BASE_ADDRESS) != XST_SUCCESS) {
      xil_printf("Error waiting for bus!\n");
    }
    XIic_Send(IIC_BASE_ADDRESS, 0x76, i2c_mux, 1, XIIC_STOP);
    if (XIic_WaitBusFree(IIC_BASE_ADDRESS) != XST_SUCCESS) {
      xil_printf("Error waiting for bus 2!\n");
    }
    xil_printf("MUX write: %x\n",*i2c_mux);
}
