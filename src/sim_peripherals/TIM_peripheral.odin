#+vet style
#+vet unused
#+vet unused-variables
#+vet unused-imports
#+vet shadowing
package peripherals

/* File containing Timer simulation for STM32H723xx
 * It is currently unfinished
 *
 * Created on: 4 nov. 2026
 *   Author: victor
 */

import "core:os"
import "core:fmt"
import "core:time"

import mcu "mcu:stm32h723xx"

import "../../plugin"

// CR1 register bit values

// 0 -> UIF status bit is not copied to CNT register bit 31;
// 1 -> UIF status bit is copied to CNT register bit 31
@(private="file") CR1_UIFREMAP_Offset :: 11
// bits [9:8], division ratio between the timer clock CK_INT frequency and the dead-time
// and sampling clock t_dts used bythe dead-time generators and the digital filters
@(private="file") CR1_CKD_Offset :: 8
@(private="file") CR1_CKD_Mask :: 0b11 << CR1_CKD_Offset
// 0 -> ARR is not buffered; 1 -> ARR is buffered
@(private="file") CR1_ARPE_Offset :: 7

// Center-aligned mode selection
@(private="file") CR1_CMS_Offset :: 5
@(private="file") CR1_CMS_Mask :: 0b11 << CR1_CMS_Offset
// The counter counts up or down depending on the direction bit (DIR)
@(private="file") CR1_CMS_EdgeAligned          :: 0b00 << CR1_CMS_Offset
// The counter counts up and down alternatively. Output compare interrupt flags of channels
// configured in output (CCxS=00 in CCMRx register) are set only when the counter is counting down
@(private="file") CR1_CMS_CenterAligned_Down   :: 0b01 << CR1_CMS_Offset
// The counter counts up and down alternatively. Output compare interrupt flags of channels
// configured in output (CCxS=00 in CCMRx register) are set only when the counter is counting up
@(private="file") CR1_CMS_CenterAligned_Up     :: 0b10 << CR1_CMS_Offset
// The counter counts up and down alternatively. Output compare interrupt flags of channels
// configured in output (CCxS=00 in CCMRx register) are set when the counter is counting up or down
@(private="file") CR1_CMS_CenterAligned_UpDown :: 0b11 << CR1_CMS_Offset

// 0 -> upcounter; 1 -> downcounter
// ReadOnly when the timer is configured in center-aligned or encoder mode
@(private="file") CR1_DIR_Offset :: 4
// one pulse mode -> counter stops counting at the next update event (CEN gets cleared)
@(private="file") CR1_OPM_Offset :: 3
@(private="file") CR1_URS_Offset :: 2
@(private="file") CR1_UDIS_Offset :: 1
@(private="file") CR1_CEN_Offset :: 0

// CR2 register bit values

// master mode selection 2
@(private="file") CR2_MMS2_Offset :: 20
@(private="file") CR2_MMS2_Mask :: 0b1111 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_Reset              :: 0b0000 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_Enable             :: 0b0001 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_Update             :: 0b0010 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_ComparePulse       :: 0b0011 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_Compare_1          :: 0b0100 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_Compare_2          :: 0b0101 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_Compare_3          :: 0b0110 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_Compare_4          :: 0b0111 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_Compare_5          :: 0b1000 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_Compare_6          :: 0b1001 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_ComparePulse_4     :: 0b1010 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_ComparePulse_6     :: 0b1011 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_ComparePulse_4r_6r :: 0b1100 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_ComparePulse_4r_6f :: 0b1101 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_ComparePulse_5r_6r :: 0b1110 << CR2_MMS2_Offset
@(private="file") CR2_MMS2_ComparePulse_5r_6f :: 0b1111 << CR2_MMS2_Offset

// Output Idle state 6
@(private="file") CR2_OIS6_Offset :: 18
// Output Idle state 5
@(private="file") CR2_OIS5_Offset :: 16
// Output Idle state 4
@(private="file") CR2_OIS4_Offset :: 14
// Output Idle state 3 (OC3N output)
@(private="file") CR2_OIS3N_Offset :: 13
// Output Idle state 3
@(private="file") CR2_OIS3_Offset :: 12
// Output Idle state 2 (OC2N output)
@(private="file") CR2_OIS2N_Offset :: 11
// Output Idle state 2
@(private="file") CR2_OIS2_Offset :: 10
// Output Idle state 1 (OC1N output)
@(private="file") CR2_OIS1N_Offset :: 9
// Output Idle state 1
@(private="file") CR2_OIS1_Offset :: 8
// TI1 selection
// 0 -> TIMxCH1 pin is connected to TI1 input
// 1 -> TIMx_CH1,CH2,CH3 are connected to the TI1 input (XOR combination)
@(private="file") CR2_TI1S_Offset :: 7

// Master mode selection
@(private="file") CR2_MMS_Offset :: 4
@(private="file") CR2_MMS_Mask :: 0b111 << CR2_MMS_Offset
@(private="file") CR2_MMS_Reset        :: 0b001
@(private="file") CR2_MMS_Update       :: 0b010
@(private="file") CR2_MMS_ComparePulse :: 0b011
@(private="file") CR2_MMS_Compare_1    :: 0b100
@(private="file") CR2_MMS_Compare_2    :: 0b101
@(private="file") CR2_MMS_Compare_3    :: 0b110
@(private="file") CR2_MMS_Compare_4    :: 0b111

// Capture/compare DMA selection
@(private="file") CR2_CCDS_Offset :: 3
// Capture/compare control update selection
@(private="file") CR2_CCUS_Offset :: 2
// Capture/compare preloaded control
@(private="file") CR2_CCPC_Offset :: 0

// SMCR register bit values

// External trigger polarity
@(private="file") SMCR_ETP_Offset :: 15
// External clock enable
@(private="file") SMCR_ECE_Offset :: 14
// External trigger prescaler
@(private="file") SMCR_ETPS_Offset :: 12
@(private="file") SMCR_ETPS_Mask :: 0b11 << SMCR_ETPS_Offset
// External trigger filter
@(private="file") SMCR_ETF_Offset :: 8
@(private="file") SMCR_ETF_Mask :: 0b1111 << SMCR_ETF_Offset
// Master/slave mode
@(private="file") SMCR_MSM_Offset :: 7

// bits [21,20,6,5,4], Trigger selection
@(private="file") SMCR_TS_0_Offset :: 4
@(private="file") SMCR_TS_1_Offset :: 5
@(private="file") SMCR_TS_2_Offset :: 6
@(private="file") SMCR_TS_3_Offset :: 20
@(private="file") SMCR_TS_4_Offset :: 21
@(private="file") SMCR_TS_0Offset_Mask :: 1 << SMCR_TS_0_Offset | 1 << SMCR_TS_1_Offset | 1 << SMCR_TS_2_Offset | 1 << SMCR_TS_3_Offset | 1 << SMCR_TS_4_Offset
@(private="file") SMCR_TS_InternalTrigger0   :: 0
@(private="file") SMCR_TS_InternalTrigger1   :: 1 << SMCR_TS_0_Offset
@(private="file") SMCR_TS_InternalTrigger2   :: 1 << SMCR_TS_1_Offset
@(private="file") SMCR_TS_InternalTrigger3   :: 1 << SMCR_TS_1_Offset | 1 << SMCR_TS_0_Offset
@(private="file") SMCR_TS_TI1_EdgeDetector   :: 1 << SMCR_TS_2_Offset
@(private="file") SMCR_TS_FilteredTimerIn1   :: 1 << SMCR_TS_2_Offset | 1 << SMCR_TS_0_Offset
@(private="file") SMCR_TS_FilteredTimerIn2   :: 1 << SMCR_TS_2_Offset | 1 << SMCR_TS_1_Offset
@(private="file") SMCR_TS_ExternalTriggerIn  :: 1 << SMCR_TS_2_Offset | 1 << SMCR_TS_1_Offset | 1 << SMCR_TS_0_Offset
@(private="file") SMCR_TS_InternalTrigger12  :: 1 << SMCR_TS_4_Offset
@(private="file") SMCR_TS_InternalTrigger13  :: 1 << SMCR_TS_4_Offset | 1 << SMCR_TS_0_Offset

// bits [16,2,1,0], Slave mode selection
@(private="file") SMCR_SMS_0_Offset :: 0
@(private="file") SMCR_SMS_1_Offset :: 1
@(private="file") SMCR_SMS_2_Offset :: 2
@(private="file") SMCR_SMS_3_Offset :: 16
@(private="file") SMCR_SMS_0Offset_Mask :: 1 << SMCR_SMS_0_Offset | 1 << SMCR_SMS_1_Offset | 1 << SMCR_SMS_2_Offset | 1 << SMCR_SMS_3_Offset
// If CEN = '1' then the prescaler is clocked directly by the internal clock
@(private="file") SMCR_SMS_Disabled      :: 0
@(private="file") SMCR_SMS_EncoderMode1  :: 1 << SMCR_SMS_0_Offset
@(private="file") SMCR_SMS_EncoderMode2  :: 1 << SMCR_SMS_1_Offset
@(private="file") SMCR_SMS_EncoderMode3  :: 1 << SMCR_SMS_1_Offset | 1 << SMCR_SMS_0_Offset
@(private="file") SMCR_SMS_ResetMode     :: 1 << SMCR_SMS_2_Offset
@(private="file") SMCR_SMS_GatedMode     :: 1 << SMCR_SMS_2_Offset | 1 << SMCR_SMS_0_Offset
@(private="file") SMCR_SMS_TriggerMode   :: 1 << SMCR_SMS_2_Offset | 1 << SMCR_SMS_1_Offset
@(private="file") SMCR_SMS_ExtClockMode  :: 1 << SMCR_SMS_2_Offset | 1 << SMCR_SMS_1_Offset | 1 << SMCR_SMS_0_Offset
// Combined reset + trigger mode
@(private="file") SMCR_SMS_ResetTrigger  :: 1 << SMCR_SMS_3_Offset

// DIER register bit values

// Trigger DMA request enable
@(private="file") DIER_TDE_Offset   :: 14
// COM DMA request enable
@(private="file") DIER_COMDE_Offset :: 13
// Capture/Compare 4 DMA request enable
@(private="file") DIER_CC4DE_Offset :: 12
// Capture/Compare 3 DMA request enable
@(private="file") DIER_CC3DE_Offset :: 11
// Capture/Compare 2 DMA request enable
@(private="file") DIER_CC2DE_Offset :: 10
// Capture/Compare 1 DMA request enable
@(private="file") DIER_CC1DE_Offset :: 9
// Update DMA request enable
@(private="file") DIER_UDE_Offset   :: 8
// Break interrupt enable
@(private="file") DIER_BIE_Offset   :: 7
// Trigger interrupt enable
@(private="file") DIER_TIE_Offset   :: 6
// COM interrupt enable
@(private="file") DIER_COMIE_Offset :: 5
// Capture/Compare 4 interrupt enable
@(private="file") DIER_CC4IE_Offset :: 4
// Capture/Compare 3 interrupt enable
@(private="file") DIER_CC3IE_Offset :: 3
// Capture/Compare 2 interrupt enable
@(private="file") DIER_CC2IE_Offset :: 2
// Capture/Compare 1 interrupt enable
@(private="file") DIER_CC1IE_Offset :: 1
// Update interrupt enable
@(private="file") DIER_UIE_Offset   :: 0

// SR register bit values

// Compare 6 interrupt flag
@(private="file") SR_CC6IF_Offset :: 17
// Compare 5 interrupt flag
@(private="file") SR_CC5IF_Offset :: 16
// System Break interrupt flag
@(private="file") SR_SBIF_Offset  :: 13
// Compare 4 overcapture flag
@(private="file") SR_CC4OF_Offset :: 12
// Compare 3 overcapture flag
@(private="file") SR_CC3OF_Offset :: 11
// Compare 2 overcapture flag
@(private="file") SR_CC2OF_Offset :: 10
// Compare 1 overcapture flag
@(private="file") SR_CC1OF_Offset :: 9
// Break 2 interrupt flag
@(private="file") SR_B2IF_Offset  :: 8
// Break interrupt flag
@(private="file") SR_BIF_Offset   :: 7
// Trigger interrupt flag
@(private="file") SR_TIF_Offset   :: 6
// COM interrupt flag
@(private="file") SR_COMIF_Offset :: 5
// Compare 4 interrupt flag
@(private="file") SR_CC4IF_Offset :: 4
// Compare 3 interrupt flag
@(private="file") SR_CC3IF_Offset :: 3
// Compare 2 interrupt flag
@(private="file") SR_CC2IF_Offset :: 2
// Compare 1 interrupt flag
@(private="file") SR_CC1IF_Offset :: 1
// Update interrupt flag
@(private="file") SR_UIF_Offset   :: 0

// EGR register bit values

// Break 2 generation
@(private="file") EGR_B2G_Offset  :: 8
// Break generation
@(private="file") EGR_BG_Offset   :: 7
// Trigger generation
@(private="file") EGR_TG_Offset   :: 6
// Capture/Compare control update generation
@(private="file") EGR_COMG_Offset :: 5
// Capture/Compare 4 generation
@(private="file") EGR_CC4G_Offset :: 4
// Capture/Compare 3 generation
@(private="file") EGR_CC3G_Offset :: 3
// Capture/Compare 2 generation
@(private="file") EGR_CC2G_Offset :: 2
// Capture/Compare 1 generation
@(private="file") EGR_CC1G_Offset :: 1
// Update generation
@(private="file") EGR_UG_Offset   :: 0

// CCMR1 output compare register bit values

// Output compare 2 clear enable
@(private="file") CCMR1_OC2CE_Offset :: 15

// Output compare 1 mode, bits 24, 14:12
@(private="file") CCMR1_OC2M_Offset3 :: 24
@(private="file") CCMR1_OC2M_Offset2 :: 14
@(private="file") CCMR1_OC2M_Offset1 :: 13
@(private="file") CCMR1_OC2M_Offset0 :: 12
@(private="file") CCMR1_OC2M_Mask :: (1 << CCMR1_OC2M_Offset3) | (1 << CCMR1_OC2M_Offset2) | (1 << CCMR1_OC2M_Offset1) | (1 << CCMR1_OC2M_Offset0)
@(private="file") CCMR1_OC2M_Value_Frozen :: 0
@(private="file") CCMR1_OC2M_Value_ActiveOnMatch :: 1 << CCMR1_OC2M_Offset0
@(private="file") CCMR1_OC2M_Value_InactiveOnMatch :: 1 << CCMR1_OC2M_Offset1
@(private="file") CCMR1_OC2M_Value_Toggle :: (1 << CCMR1_OC2M_Offset1) | (1 << CCMR1_OC2M_Offset0)
@(private="file") CCMR1_OC2M_Value_ForceInactive :: (1 << CCMR1_OC2M_Offset2)
@(private="file") CCMR1_OC2M_Value_ForceActive :: (1 << CCMR1_OC2M_Offset2) | (1 << CCMR1_OC2M_Offset0)
@(private="file") CCMR1_OC2M_Value_PWM1 :: (1 << CCMR1_OC2M_Offset2) | (1 << CCMR1_OC2M_Offset1)
@(private="file") CCMR1_OC2M_Value_PWM2 :: (1 << CCMR1_OC2M_Offset2) | (1 << CCMR1_OC2M_Offset1) | (1 << CCMR1_OC2M_Offset0)
@(private="file") CCMR1_OC2M_Value_RetriggerableOPM1 :: (1 << CCMR1_OC2M_Offset3)
@(private="file") CCMR1_OC2M_Value_RetriggerableOPM2 :: (1 << CCMR1_OC2M_Offset3) | (1 << CCMR1_OC2M_Offset0)
@(private="file") CCMR1_OC2M_Value_CombinedPWM1 :: (1 << CCMR1_OC2M_Offset3) | (1 << CCMR1_OC2M_Offset2)
@(private="file") CCMR1_OC2M_Value_CombinedPWM2 :: (1 << CCMR1_OC2M_Offset3) | (1 << CCMR1_OC2M_Offset2) | (1 << CCMR1_OC2M_Offset0)
@(private="file") CCMR1_OC2M_Value_AsymmetricPWM1 :: (1 << CCMR1_OC2M_Offset3) | (1 << CCMR1_OC2M_Offset2) | (1 << CCMR1_OC2M_Offset1)
@(private="file") CCMR1_OC2M_Value_AsymmetricPWM2 :: (1 << CCMR1_OC2M_Offset3) | (1 << CCMR1_OC2M_Offset2) | (1 << CCMR1_OC2M_Offset1) | (1 << CCMR1_OC2M_Offset0)

// Output compare 2 preload enable
@(private="file") CCMR1_OC2PE_Offset :: 11
// Output compare 2 fast enable
@(private="file") CCMR1_OC2FE_Offset :: 10
// Capture/Compare 2 selection
@(private="file") CCMR1_CC2S_Offset :: 8
@(private="file") CCMR1_CC2S_Mask :: 0b11 << CCMR1_CC1S_Offset

// Output compare 1 clear enable
@(private="file") CCMR1_OC1CE_Offset :: 7

// Output compare 1 mode, bits 16, 6:4
@(private="file") CCMR1_OC1M_Offset3 :: 16
@(private="file") CCMR1_OC1M_Offset2 :: 6
@(private="file") CCMR1_OC1M_Offset1 :: 5
@(private="file") CCMR1_OC1M_Offset0 :: 4
@(private="file") CCMR1_OC1M_Mask :: (1 << CCMR1_OC1M_Offset3) | (1 << CCMR1_OC1M_Offset2) | (1 << CCMR1_OC1M_Offset1) | (1 << CCMR1_OC1M_Offset0)
@(private="file") CCMR1_OC1M_Value_Frozen :: 0
@(private="file") CCMR1_OC1M_Value_ActiveOnMatch :: 1 << CCMR1_OC1M_Offset0
@(private="file") CCMR1_OC1M_Value_InactiveOnMatch :: 1 << CCMR1_OC1M_Offset1
@(private="file") CCMR1_OC1M_Value_Toggle :: (1 << CCMR1_OC1M_Offset1) | (1 << CCMR1_OC1M_Offset0)
@(private="file") CCMR1_OC1M_Value_ForceInactive :: (1 << CCMR1_OC1M_Offset2)
@(private="file") CCMR1_OC1M_Value_ForceActive :: (1 << CCMR1_OC1M_Offset2) | (1 << CCMR1_OC1M_Offset0)
@(private="file") CCMR1_OC1M_Value_PWM1 :: (1 << CCMR1_OC1M_Offset2) | (1 << CCMR1_OC1M_Offset1)
@(private="file") CCMR1_OC1M_Value_PWM2 :: (1 << CCMR1_OC1M_Offset2) | (1 << CCMR1_OC1M_Offset1) | (1 << CCMR1_OC1M_Offset0)
@(private="file") CCMR1_OC1M_Value_RetriggerableOPM1 :: (1 << CCMR1_OC1M_Offset3)
@(private="file") CCMR1_OC1M_Value_RetriggerableOPM2 :: (1 << CCMR1_OC1M_Offset3) | (1 << CCMR1_OC1M_Offset0)
@(private="file") CCMR1_OC1M_Value_CombinedPWM1 :: (1 << CCMR1_OC1M_Offset3) | (1 << CCMR1_OC1M_Offset2)
@(private="file") CCMR1_OC1M_Value_CombinedPWM2 :: (1 << CCMR1_OC1M_Offset3) | (1 << CCMR1_OC1M_Offset2) | (1 << CCMR1_OC1M_Offset0)
@(private="file") CCMR1_OC1M_Value_AsymmetricPWM1 :: (1 << CCMR1_OC1M_Offset3) | (1 << CCMR1_OC1M_Offset2) | (1 << CCMR1_OC1M_Offset1)
@(private="file") CCMR1_OC1M_Value_AsymmetricPWM2 :: (1 << CCMR1_OC1M_Offset3) | (1 << CCMR1_OC1M_Offset2) | (1 << CCMR1_OC1M_Offset1) | (1 << CCMR1_OC1M_Offset0)

// Output compare 1 preload enable
@(private="file") CCMR1_OC1PE_Offset :: 3
// Output compare 1 fast enable
@(private="file") CCMR1_OC1FE_Offset :: 2
// Capture/Compare 1 selection
@(private="file") CCMR1_CC1S_Offset :: 0
@(private="file") CCMR1_CC1S_Mask :: 0b11 << CCMR1_CC1S_Offset

// CCMR2 output compare register bit values

// Output compare 2 clear enable
@(private="file") CCMR2_OC4CE_Offset :: CCMR1_OC2CE_Offset

// Output compare 1 mode, bits 24, 14:12
@(private="file") CCMR2_OC4M_Offset3 :: CCMR1_OC2M_Offset3
@(private="file") CCMR2_OC4M_Offset2 :: CCMR1_OC2M_Offset2
@(private="file") CCMR2_OC4M_Offset1 :: CCMR1_OC2M_Offset1
@(private="file") CCMR2_OC4M_Offset0 :: CCMR1_OC2M_Offset0
@(private="file") CCMR2_OC4M_Mask :: CCMR1_OC2M_Mask
@(private="file") CCMR2_OC4M_Value_Frozen :: CCMR1_OC2M_Value_Frozen
@(private="file") CCMR2_OC4M_Value_ActiveOnMatch :: CCMR1_OC2M_Value_ActiveOnMatch
@(private="file") CCMR2_OC4M_Value_InactiveOnMatch :: CCMR1_OC2M_Value_InactiveOnMatch
@(private="file") CCMR2_OC4M_Value_Toggle :: CCMR1_OC2M_Value_Toggle
@(private="file") CCMR2_OC4M_Value_ForceInactive :: CCMR1_OC2M_Value_ForceInactive
@(private="file") CCMR2_OC4M_Value_ForceActive :: CCMR1_OC2M_Value_ForceActive
@(private="file") CCMR2_OC4M_Value_PWM1 :: CCMR1_OC2M_Value_PWM1
@(private="file") CCMR2_OC4M_Value_PWM2 :: CCMR1_OC2M_Value_PWM2
@(private="file") CCMR2_OC4M_Value_RetriggerableOPM1 :: CCMR1_OC2M_Value_RetriggerableOPM1
@(private="file") CCMR2_OC4M_Value_RetriggerableOPM2 :: CCMR1_OC2M_Value_RetriggerableOPM2
@(private="file") CCMR2_OC4M_Value_CombinedPWM1 :: CCMR1_OC2M_Value_CombinedPWM1
@(private="file") CCMR2_OC4M_Value_CombinedPWM2 :: CCMR1_OC2M_Value_CombinedPWM2
@(private="file") CCMR2_OC4M_Value_AsymmetricPWM1 :: CCMR1_OC2M_Value_AsymmetricPWM1
@(private="file") CCMR2_OC4M_Value_AsymmetricPWM2 :: CCMR1_OC2M_Value_AsymmetricPWM2

// Output compare 2 preload enable
@(private="file") CCMR2_OC4PE_Offset :: CCMR1_OC2PE_Offset
// Output compare 2 fast enable
@(private="file") CCMR2_OC4FE_Offset :: CCMR1_OC2FE_Offset
// Capture/Compare 2 selection
@(private="file") CCMR2_CC4S_Offset :: CCMR1_CC2S_Offset
@(private="file") CCMR2_CC4S_Mask :: CCMR1_CC2S_Mask

// Output compare 1 clear enable
@(private="file") CCMR2_OC3CE_Offset :: CCMR1_OC1CE_Offset

// Output compare 1 mode, bits 16, 6:4
@(private="file") CCMR2_OC3M_Offset3 :: CCMR1_OC1M_Offset3
@(private="file") CCMR2_OC3M_Offset2 :: CCMR1_OC1M_Offset2
@(private="file") CCMR2_OC3M_Offset1 :: CCMR1_OC1M_Offset1
@(private="file") CCMR2_OC3M_Offset0 :: CCMR1_OC1M_Offset0
@(private="file") CCMR2_OC3M_Mask :: CCMR1_OC1M_Mask
@(private="file") CCMR2_OC3M_Value_Frozen :: CCMR1_OC1M_Value_Frozen
@(private="file") CCMR2_OC3M_Value_ActiveOnMatch :: CCMR1_OC1M_Value_ActiveOnMatch
@(private="file") CCMR2_OC3M_Value_InactiveOnMatch :: CCMR1_OC1M_Value_InactiveOnMatch
@(private="file") CCMR2_OC3M_Value_Toggle :: CCMR1_OC1M_Value_Toggle
@(private="file") CCMR2_OC3M_Value_ForceInactive :: CCMR1_OC1M_Value_ForceInactive
@(private="file") CCMR2_OC3M_Value_ForceActive :: CCMR1_OC1M_Value_ForceActive
@(private="file") CCMR2_OC3M_Value_PWM1 :: CCMR1_OC1M_Value_PWM1
@(private="file") CCMR2_OC3M_Value_PWM2 :: CCMR1_OC1M_Value_PWM2
@(private="file") CCMR2_OC3M_Value_RetriggerableOPM1 :: CCMR1_OC1M_Value_RetriggerableOPM1
@(private="file") CCMR2_OC3M_Value_RetriggerableOPM2 :: CCMR1_OC1M_Value_RetriggerableOPM2
@(private="file") CCMR2_OC3M_Value_CombinedPWM1 :: CCMR1_OC1M_Value_CombinedPWM1
@(private="file") CCMR2_OC3M_Value_CombinedPWM2 :: CCMR1_OC1M_Value_CombinedPWM2
@(private="file") CCMR2_OC3M_Value_AsymmetricPWM1 :: CCMR1_OC1M_Value_AsymmetricPWM1
@(private="file") CCMR2_OC3M_Value_AsymmetricPWM2 :: CCMR1_OC1M_Value_AsymmetricPWM2

// Output compare 1 preload enable
@(private="file") CCMR2_OC3PE_Offset :: CCMR1_OC1PE_Offset
// Output compare 1 fast enable
@(private="file") CCMR2_OC3FE_Offset :: CCMR1_OC1FE_Offset
// Capture/Compare 1 selection
@(private="file") CCMR2_CC3S_Offset :: CCMR1_CC1S_Offset
@(private="file") CCMR2_CC3S_Mask :: CCMR1_CC1S_Mask

// TODO: CCER register bit values

// CNT register bit values

// read-only copy of the UIF bit of the TIMx_ISR register
// or 0, if UIFREMAP bit in CR1 is reset
@(private="file") CNT_UIFCPY_Offset :: 31

// PSC register bit values
// only PSC[15:0] prescaler value is here

// ARR register bit values
// only ARR[31:0] auto-reload value is here

// RCR register bit values
// only REP[15:0] repetition counter value is here

// TODO: CCRx

// BDTR register bit values

// Break2 bidirectional
@(private="file") BDTR_BK2BID_Offset  :: 29
// Break bidirectional
@(private="file") BDTR_BKBID_Offset   :: 28
// Break2 disarm
@(private="file") BDTR_BK2DSRM_Offset :: 27
// Break disarm
@(private="file") BDTR_BKDSRM_Offset  :: 26
// Break 2 polarity
@(private="file") BDTR_BK2P_Offset    :: 25
// Break 2 enable
@(private="file") BDTR_BK2E_Offset    :: 24
// Break 2 filter
@(private="file") BDTR_BK2F_Offset    :: 20
@(private="file") BDTR_BK2F_Mask      :: 0b1111 << BDTR_BK2F_Offset
// Break filter
@(private="file") BDTR_BKF_Offset     :: 16
@(private="file") BDTR_BKF_Mask       :: 0b1111 << BDTR_BKF_Offset
// Main output enable
@(private="file") BDTR_MOE_Offset     :: 15
// Automatic output enable
@(private="file") BDTR_AOE_Offset     :: 14
// Break polarity
@(private="file") BDTR_BKP_Offset     :: 13
// Break enable
@(private="file") BDTR_BKE_Offset     :: 12
// Off-state selection for Run mode
@(private="file") BDTR_OSSR_Offset    :: 11
// Off-state selection for Idle mode
@(private="file") BDTR_OSSI_Offset    :: 10
// Lock configuration
@(private="file") BDTR_LOCK_Offset    :: 8
@(private="file") BDTR_LOCK_Mask      :: 0b11 << BDTR_LOCK_Offset
// Dead-time generator setup
@(private="file") BDTR_DTG_Offset     :: 0
@(private="file") BDTR_DTG_Mask       :: 0xFF << BDTR_DTG_Offset

// DCR register bit values

// DMA burst length
@(private="file") DCR_DBL_Offset :: 8
@(private="file") DCR_DBL_Mask   :: 0b1111 << DCR_DBL_Offset
// DMA base address
@(private="file") DCR_DBA_Offset :: 0
@(private="file") DCR_DBA_Mask   :: 0b1111 << DCR_DBA_Offset

// DMAR register bit values
// Only DMAB[31:0] is here, DMA register for burst accesses

// TODO: AFx

// TISEL register bit values
// these mean different things per timer

@(private="file") TISEL_TI4SEL_Offset :: 24
@(private="file") TISEL_TI4SEL_Mask :: 0b1111 << TISEL_TI4SEL_Offset
@(private="file") TISEL_TI3SEL_Offset :: 16
@(private="file") TISEL_TI3SEL_Mask :: 0b1111 << TISEL_TI3SEL_Offset
@(private="file") TISEL_TI2SEL_Offset :: 8
@(private="file") TISEL_TI2SEL_Mask :: 0b1111 << TISEL_TI2SEL_Offset
@(private="file") TISEL_TI1SEL_Offset :: 0
@(private="file") TISEL_TI1SEL_Mask :: 0b1111 << TISEL_TI1SEL_Offset

@(private="file")
Counting_Mode :: enum u8 {
  Up,
  Down,
  UpDown,
}

@(private="file")
Interrupt_Mode :: enum u8 {
  // interrupt when CNT reaches ARR value
  Up,
  // interrupt when CNT reaches 0
  Down,
  // interrupt when CNT reaches 0 or ARR value
  UpDown,
}

@(private="file")
Channel_Mode :: enum u8 {
  Output = 0b00,
  // only output is simulated for now
  Input_TI4 = 0b01,
  Input_TI3 = 0b10,
  Input_TRC = 0b11,
}

@(private="file")
Channel_OutputCompare_Mode :: enum u8 {
  Frozen            = 0b0000,
  ActiveOnMatch     = 0b0001,
  InactiveOnMatch   = 0b0010,
  Toggle            = 0b0011,
  ForceInactive     = 0b0100,
  ForceActive       = 0b0101,
  PWM1              = 0b0110,
  PWM2              = 0b0111,
  RetriggerableOPM1 = 0b1000,
  RetriggerableOPM2 = 0b1001,
  CombinedPWM1      = 0b1100,
  CombinedPWM2      = 0b1101,
  AsymmetricPWM1    = 0b1110,
  AsymmetricPWM2    = 0b1111,
}

@(private="file")
Channel_Polarity :: enum u8 {
  ActiveHigh = 0,
  ActiveLow = 1,
}

@(private="file")
TIM_Channel :: struct {
  mode: Channel_Mode,
  // CCER CCxE bit is 1 (true) or 0 (false)
  enabled: b8,

  // Fields used when channel is configured as .Output

  polarity: Channel_Polarity,
  // OCxRef is cleared as soon as a High level is detected on ETRF input
  // (external trigger filter input) (true) or is unaffected (false)
  clear_enabled: b8,
  output_mode: Channel_OutputCompare_Mode,
  // Changes to CCRx are done only on update event / done immediately
  preload_enabled: b8,
  // Fast mode is enabled/disabled, only in PWM mode 1 or 2
  // on disabled, minimum delay to activate CCx output when
  //    an edge occurs on the trigger input is 5 clock cycles
  // on enabled, minimum delay is reduced to 3 clock cycles
  // More info in reference manual.
  fast_enabled: b8,
}

@(private="file")
TIM_Context :: struct {
  tim: ^mcu.TIM,
  // Irq address for the counter
  irq_addr: ^#type proc "c"(),

  rcc_enabled_reg: ^u32,
  rcc_enabled_bit: u8,
  // Given at init time: 1,2,3,4,5,6,7,8,12,13,14,15,16,17,23 or 24
  tim_num: u8,
  // Irq number for the counter
  irq_num: u8,

  /* the timer is 32 bits wide (register offsets are the same as 16 bit timers)
   * Timers: {2,5,23,24}
   */
  is_32bit: b8,
  /* the timer supports break input
   * Timers: {1,8,15,16,17}
   */
  is_break: b8,
  /* the timer has at least x capture compare channels
   * 2 cc channels: Timers: {1,2,3,4,5,8,12,15,23,24}
   * 3 cc channels: Timers: {1,2,3,4,5,8,23,24}
   * 4 cc channels: Timers: {1,2,3,4,5,8,23,24}
   */
  has_ccx: [4]b8,
  /* the timer doesn't support counting down or both up and down
   * Timers: {6,7,12,13,14,15,16,17}
   */
  only_supports_upcounting: b8,

  // cached values (to avoid using lots of bitwise ops in step())

  // true when CR1 CEN is 1 else false
  counting: b8,
  counting_mode: Counting_Mode,
  interrupt_mode: Interrupt_Mode,
  channels: [4]TIM_Channel,

  prev_cr1: u32,
  prev_ccmr1: u32,
  prev_ccmr2: u32,
  prev_ccer: u32,
}

@(private="file")
call_update_interrupt :: proc(memory: ^Memory, ctx: ^TIM_Context)
{
  ctx.tim.SR |= 1 << SR_UIF_Offset
  ctx.irq_addr^()

  event: plugin.Recv_Event
  event.variant = u32(plugin.TIM_Recv_Event_Variant.TIM_UP_Interrupt)
  event.as.tim.tim_num = ctx.tim_num
  enqueue_event(memory, &event, .TIM)
}

@(private="file")
handle_cr1 :: proc(ctx: ^TIM_Context, memory: ^Memory)
{
  if ctx.tim.CR1 == ctx.prev_cr1 {
    return
  }

  diff_bits := ~(ctx.tim.CR1 & ctx.prev_cr1)

  ctx.counting = b8((ctx.tim.CR1 >> CR1_CEN_Offset) & 1) && ctx.tim.ARR != 0

  if (diff_bits & (1 << CR1_CEN_Offset)) != 0 {
    event: plugin.Recv_Event
    event.as.tim.enabled = (ctx.tim.CR1 & (1 << CR1_CEN_Offset)) != 0
    event.variant = u32(plugin.TIM_Recv_Event_Variant.TIM_CEN)
    event.as.tim.tim_num = ctx.tim_num
    enqueue_event(memory, &event, .TIM)
  }

  if (ctx.tim.CR1 & (1 << CR1_DIR_Offset)) != 0 {
    if ctx.only_supports_upcounting {
      fmt.eprintfln("[ERROR] trying to set TIM%d to count down with DIR bit, when it only supports upcounting",
        ctx.tim_num,
      )
      os.exit(1)
    } else {
      upcounting := ((ctx.tim.CR1 >> CR1_DIR_Offset) & 1) == 0
      ctx.counting_mode = .Up if upcounting else .Down
      ctx.interrupt_mode = .Up if upcounting else .Down
    }
  }

  if (ctx.tim.CR1 & (1 << CR1_CMS_Offset)) != 0 {
    if ctx.only_supports_upcounting {
      fmt.eprintfln("[ERROR] trying to set TIM%d to center aligned mode with CMS bits, when it only supports upcounting",
        ctx.tim_num,
      )
      os.exit(1)
    } else {
      bits := ctx.tim.CR1 & CR1_CMS_Mask
      if bits == CR1_CMS_EdgeAligned {
        upcounting := ((ctx.tim.CR1 >> CR1_DIR_Offset) & 1) == 0
        ctx.counting_mode = .Up if upcounting else .Down
        ctx.interrupt_mode = .Up if upcounting else .Down
      } else if bits == CR1_CMS_CenterAligned_Down {
        ctx.counting_mode = .UpDown
        ctx.interrupt_mode = .Down
      } else if bits == CR1_CMS_CenterAligned_Up {
        ctx.counting_mode = .UpDown
        ctx.interrupt_mode = .Up
      } else if bits == CR1_CMS_CenterAligned_UpDown {
        ctx.counting_mode = .UpDown
        ctx.interrupt_mode = .UpDown
      } else {
        unreachable()
      }
    }
  }
}

@(private="file")
handle_ccer :: proc(ctx: ^TIM_Context, memory: ^Memory, send_cfg_event: ^[4]bool)
{
  if ctx.tim.CCER == ctx.prev_ccer {
    return
  }

  diff_bits := ~(ctx.tim.CCER & ctx.prev_ccer)

  for idx: u32 = 0; idx < 4; idx += 1 {
    channel := &ctx.channels[idx]
    send_cfg_event[idx] |= (diff_bits & (0x0F << (idx*4))) != 0

    if (diff_bits & (1 << (idx*4 + 3))) != 0 {
      // CCxNP
      bit := ctx.tim.CCER & (1 << (idx*4 + 3))
      if ctx.counting && channel.enabled && channel.mode == .Output && bit != 0 {
        fmt.eprintfln(
          "[ERROR] Set bit CC%dNP of TIM%d to '1', when it should be cleared while channel %d is in output mode",
          idx, ctx.tim_num, idx,
        )
        os.exit(1)
      }
    }

    // reserved bit idx*4 + 2

    if (diff_bits & (1 << (idx*4 + 1))) != 0 {
      // CCxP
      bit := (ctx.tim.CCER >> (idx*4 + 1)) & 1
      channel.polarity = Channel_Polarity(bit)
    }

    if (diff_bits & (1 << (idx*4 + 0))) != 0 {
      // CCxE
      bit := (ctx.tim.CCER >> (idx*4 + 0)) & 1
      channel.enabled = b8(bit)
    }
  }

  return
}

handle_ccmrx :: proc(ctx: ^TIM_Context, memory: ^Memory, ccmrx: ^u32, prev_ccmrx: ^u32, channel_base: u32, send_cfg_event: ^[4]bool)
{
  if ccmrx^ == prev_ccmrx^ {
    return
  }

  diff_bits := ~(ccmrx^ & prev_ccmrx^)

  // CCMRx bits for output channel are just offset from their base, they still work the same
  for idx: u32 = 0; idx < 2; idx += 1 {
    channel := &ctx.channels[channel_base + idx]

    base := idx * 8
    send_cfg_event[channel_base + idx] |= (
      0 != (diff_bits & (
        (1 << (CCMR1_OC1CE_Offset + base)) |
        (CCMR1_OC1M_Mask << base) |
        (1 << (CCMR1_OC1PE_Offset + base)) |
        (1 << (CCMR1_OC1FE_Offset + base)) |
        (CCMR1_CC1S_Mask << base)
      ))
    )

    if send_cfg_event[idx] {
      if !ctx.has_ccx[channel_base + idx] {
        fmt.eprintfln("[ERROR] Trying to configure channel %d of timer %d, when it's not part of TIM%d",
          channel_base + idx, ctx.tim_num, ctx.tim_num,
        )
        os.exit(1)
      }
    }

    if (diff_bits & (1 << (CCMR1_OC1CE_Offset + base))) != 0 {
      channel.clear_enabled = (ccmrx^ & (1 << (CCMR1_OC1CE_Offset + base))) != 0
    }

    if (diff_bits & (CCMR1_OC1M_Mask << base)) != 0 {
      channel.output_mode = Channel_OutputCompare_Mode(
        (ccmrx^ & (CCMR1_OC1M_Mask << base)) >> (CCMR1_OC1M_Offset0 + base),
      )
    }

    if (diff_bits & (1 << (CCMR1_OC1PE_Offset + base))) != 0 {
      channel.preload_enabled = (ccmrx^ & (1 << (CCMR1_OC1PE_Offset + base))) != 0
    }

    if (diff_bits & (1 << (CCMR1_OC1FE_Offset + base))) != 0 {
      channel.fast_enabled = (ccmrx^ & (1 << (CCMR1_OC1PE_Offset + base))) != 0
    }

    if (diff_bits & (CCMR1_CC1S_Mask << base)) != 0 {
      channel.mode = Channel_Mode(
        (ccmrx^ & (CCMR1_CC1S_Mask << base)) >> (CCMR1_CC1S_Offset + base),
      )
    }
  }

  return
}

TIM_handler :: proc(rawctx, this_rawctx: rawptr)
{
  memory := cast(^Memory)rawctx
  ctx := cast(^TIM_Context)this_rawctx

  handle_cr1(ctx, memory)
  ch_cfg_events: [4]bool
  handle_ccer(ctx, memory, &ch_cfg_events)
  handle_ccmrx(ctx, memory, &ctx.tim.CCMR1, &ctx.prev_ccmr1, 0, &ch_cfg_events)
  handle_ccmrx(ctx, memory, &ctx.tim.CCMR2, &ctx.prev_ccmr2, 2, &ch_cfg_events)

  for should_send_event, idx in ch_cfg_events {
    if should_send_event {
      fmt.printfln("[TODO] Send an event here for channel %d", idx)
      event: plugin.Recv_Event
      event.variant = u32(plugin.TIM_Recv_Event_Variant.TIM_ConfigPWM)
      event.as.tim = (cast(^plugin.TIM_Recv_Event)(
        uintptr(&ctx.channels[idx]) + offset_of(TIM_Channel, enabled)
      ))^
      event.as.tim.channel = u8(idx)
      event.as.tim.tim_num = ctx.tim_num
      enqueue_event(memory, &event, .TIM)
    }
  }

  if (ctx.tim.CNT > 0x0000_FFFF) && !ctx.is_32bit {
    fmt.printfln("[WARN] Wrote a 32 bit value in CNT register for TIM%d, which is 16 bit",
      ctx.tim_num,
    )
    ctx.tim.CNT &= 0x0000_FFFF
  }

  if (ctx.tim.ARR > 0x0000_FFFF) && !ctx.is_32bit {
    fmt.printfln("[WARN] Wrote a 32 bit value in ARR register for TIM%d, which is 16 bit",
      ctx.tim_num,
    )
    ctx.tim.ARR &= 0x0000_FFFF
  }

  if (ctx.tim.CCR1 > 0x0000_FFFF) && !ctx.is_32bit {
    fmt.printfln("[WARN] Wrote a 32 bit value in CCR1 register for TIM%d, which is 16 bit",
      ctx.tim_num,
    )
    ctx.tim.CCR1 &= 0x0000_FFFF
  }
  if (ctx.tim.CCR2 > 0x0000_FFFF) && !ctx.is_32bit {
    fmt.printfln("[WARN] Wrote a 32 bit value in CCR2 register for TIM%d, which is 16 bit",
      ctx.tim_num,
    )
    ctx.tim.CCR2 &= 0x0000_FFFF
  }
  if (ctx.tim.CCR3 > 0x0000_FFFF) && !ctx.is_32bit {
    fmt.printfln("[WARN] Wrote a 32 bit value in CCR3 register for TIM%d, which is 16 bit",
      ctx.tim_num,
    )
    ctx.tim.CCR3 &= 0x0000_FFFF
  }
  if (ctx.tim.CCR4 > 0x0000_FFFF) && !ctx.is_32bit {
    fmt.printfln("[WARN] Wrote a 32 bit value in CCR4 register for TIM%d, which is 16 bit",
      ctx.tim_num,
    )
    ctx.tim.CCR4 &= 0x0000_FFFF
  }
}

TIM_step :: proc(rawctx, this_rawctx: rawptr, step_time: time.Duration)
{
  memory := cast(^Memory)rawctx
  ctx := cast(^TIM_Context)this_rawctx

  rcc_is_on := (ctx.rcc_enabled_reg^ & (1 << u32(ctx.rcc_enabled_bit))) != 0
  if rcc_is_on && ctx.counting {
    // the timer clock is on and the counter is enabled

    // TODO: Make sure to use the whole clock tree here.
    time_change := i64(step_time) / (i64(ctx.tim.PSC) + 1)

    shouldChangeDirection := false
    shouldCallInterrupt := false

    new_cnt: i64
    if (ctx.tim.CR1 & (1 << CR1_DIR_Offset)) != 0 {
      // downcounter
      new_cnt = i64(ctx.tim.CNT) - time_change
      if new_cnt < 0 {
        new_cnt = -new_cnt

        // Edge aligned or interrupt when down
        shouldCallInterrupt = ctx.interrupt_mode == .Down || ctx.interrupt_mode == .UpDown
        shouldChangeDirection = ctx.counting_mode == .UpDown
      }
    } else {
      // upcounter
      new_cnt = i64(ctx.tim.CNT) - time_change
      if new_cnt >= i64(ctx.tim.ARR) {
        new_cnt = new_cnt - i64(ctx.tim.ARR)

        // Edge aligned or interrupt when up
        shouldCallInterrupt = ctx.interrupt_mode == .Up || ctx.interrupt_mode == .UpDown
        shouldChangeDirection = ctx.counting_mode == .UpDown
      }
    }

    if shouldCallInterrupt {
      call_update_interrupt(memory, ctx)
    }

    if shouldChangeDirection {
      // XOR only the DIR bit, keep the rest the same
      newCR1 :=
        (ctx.tim.CR1 & (1 << CR1_DIR_Offset)) |
        (~ctx.tim.CR1 & (1 << CR1_DIR_Offset))

      ctx.prev_cr1 = newCR1
      ctx.tim.CR1 = newCR1
    }

    ctx.tim.CNT = u32(new_cnt)
  }
}

TIM1_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB2ENR_TIM1EN_Offset :: 0

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM1_base
  ctx.tim_num = 1
  // This is the irq for the CNT
  ctx.irq_num = mcu.TIM1_UP_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB2ENR
  ctx.rcc_enabled_bit = RCC_APB2ENR_TIM1EN_Offset
  ctx.is_32bit = true
  ctx.is_break = true
  ctx.has_ccx[2-1] = true
  ctx.has_ccx[3-1] = true
  ctx.has_ccx[4-1] = true
  ctx.only_supports_upcounting = false

  return TIM_generic_setup(memory, ctx)
}

TIM2_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB1LENR_TIM2EN_Offset :: 0

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM2_base
  ctx.tim_num = 2
  ctx.irq_num = mcu.TIM2_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB1LENR
  ctx.rcc_enabled_bit = RCC_APB1LENR_TIM2EN_Offset
  ctx.is_32bit = false
  ctx.is_break = false
  ctx.has_ccx[2-1] = true
  ctx.has_ccx[3-1] = true
  ctx.has_ccx[4-1] = true
  ctx.only_supports_upcounting = false

  return TIM_generic_setup(memory, ctx)
}

TIM3_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB1LENR_TIM3EN_Offset :: 1

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM3_base
  ctx.tim_num = 3
  ctx.irq_num = mcu.TIM3_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB1LENR
  ctx.rcc_enabled_bit = RCC_APB1LENR_TIM3EN_Offset
  ctx.is_32bit = false
  ctx.is_break = false
  ctx.has_ccx[2-1] = true
  ctx.has_ccx[3-1] = true
  ctx.has_ccx[4-1] = true
  ctx.only_supports_upcounting = false

  return TIM_generic_setup(memory, ctx)
}

TIM4_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB1LENR_TIM4EN_Offset :: 2

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM4_base
  ctx.tim_num = 4
  ctx.irq_num = mcu.TIM4_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB1LENR
  ctx.rcc_enabled_bit = RCC_APB1LENR_TIM4EN_Offset
  ctx.is_32bit = false
  ctx.is_break = false
  ctx.has_ccx[2-1] = true
  ctx.has_ccx[3-1] = true
  ctx.has_ccx[4-1] = true
  ctx.only_supports_upcounting = false

  return TIM_generic_setup(memory, ctx)
}

TIM5_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB1LENR_TIM5EN_Offset :: 3

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM5_base
  ctx.tim_num = 5
  ctx.irq_num = mcu.TIM5_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB1LENR
  ctx.rcc_enabled_bit = RCC_APB1LENR_TIM5EN_Offset
  ctx.is_32bit = true
  ctx.is_break = false
  ctx.has_ccx[2-1] = true
  ctx.has_ccx[3-1] = true
  ctx.has_ccx[4-1] = true
  ctx.only_supports_upcounting = false

  return TIM_generic_setup(memory, ctx)
}

TIM6_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB1LENR_TIM6EN_Offset :: 4

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM6_base
  ctx.tim_num = 6
  // TIM6 irq is shared with DAC
  ctx.irq_num = mcu.TIM6_DAC_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB1LENR
  ctx.rcc_enabled_bit = RCC_APB1LENR_TIM6EN_Offset
  ctx.is_32bit = false
  ctx.is_break = false
  ctx.has_ccx[2-1] = false
  ctx.has_ccx[3-1] = false
  ctx.has_ccx[4-1] = false
  ctx.only_supports_upcounting = true

  return TIM_generic_setup(memory, ctx)
}

TIM7_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB1LENR_TIM7EN_Offset :: 5

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM7_base
  ctx.tim_num = 7
  ctx.irq_num = mcu.TIM7_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB1LENR
  ctx.rcc_enabled_bit = RCC_APB1LENR_TIM7EN_Offset
  ctx.is_32bit = false
  ctx.is_break = false
  ctx.has_ccx[2-1] = false
  ctx.has_ccx[3-1] = false
  ctx.has_ccx[4-1] = false
  ctx.only_supports_upcounting = true

  return TIM_generic_setup(memory, ctx)
}

TIM8_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB2ENR_TIM8EN_Offset :: 1

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM8_base
  ctx.tim_num = 8
  ctx.irq_num = mcu.TIM8_UP_TIM13_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB2ENR
  ctx.rcc_enabled_bit = RCC_APB2ENR_TIM8EN_Offset
  ctx.is_32bit = false
  ctx.is_break = true
  ctx.has_ccx[2-1] = true
  ctx.has_ccx[3-1] = true
  ctx.has_ccx[4-1] = true
  ctx.only_supports_upcounting = false

  return TIM_generic_setup(memory, ctx)
}

TIM12_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB1LENR_TIM12EN_Offset :: 6

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM12_base
  ctx.tim_num = 12
  // TIM12 irq is shared with TIM8 brk irq
  ctx.irq_num = mcu.TIM8_BRK_TIM12_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB1LENR
  ctx.rcc_enabled_bit = RCC_APB1LENR_TIM12EN_Offset
  ctx.is_32bit = false
  ctx.is_break = false
  ctx.has_ccx[2-1] = true
  ctx.has_ccx[3-1] = false
  ctx.has_ccx[4-1] = false
  ctx.only_supports_upcounting = true

  return TIM_generic_setup(memory, ctx)
}

TIM13_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB1LENR_TIM13EN_Offset :: 7

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM13_base
  ctx.tim_num = 13
  // TIM13 irq is shared with TIM8 irq
  ctx.irq_num = mcu.TIM8_UP_TIM13_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB1LENR
  ctx.rcc_enabled_bit = RCC_APB1LENR_TIM13EN_Offset
  ctx.is_32bit = false
  ctx.is_break = false
  ctx.has_ccx[2-1] = false
  ctx.has_ccx[3-1] = false
  ctx.has_ccx[4-1] = false
  ctx.only_supports_upcounting = true

  return TIM_generic_setup(memory, ctx)
}

TIM14_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB1LENR_TIM14EN_Offset :: 8

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM14_base
  ctx.tim_num = 14
  // TIM14 irq is shared with TIM8 com trigger irq
  ctx.irq_num = mcu.TIM8_TRG_COM_TIM14_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB1LENR
  ctx.rcc_enabled_bit = RCC_APB1LENR_TIM14EN_Offset
  ctx.is_32bit = false
  ctx.is_break = false
  ctx.has_ccx[2-1] = false
  ctx.has_ccx[3-1] = false
  ctx.has_ccx[4-1] = false
  ctx.only_supports_upcounting = true

  return TIM_generic_setup(memory, ctx)
}

TIM15_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB2ENR_TIM15EN_Offset :: 16

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM15_base
  ctx.tim_num = 15
  ctx.irq_num = mcu.TIM15_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB2ENR
  ctx.rcc_enabled_bit = RCC_APB2ENR_TIM15EN_Offset
  ctx.is_32bit = false
  ctx.is_break = true
  ctx.has_ccx[2-1] = true
  ctx.has_ccx[3-1] = false
  ctx.has_ccx[4-1] = false
  ctx.only_supports_upcounting = true

  return TIM_generic_setup(memory, ctx)
}

TIM16_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB2ENR_TIM16EN_Offset :: 17

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM16_base
  ctx.tim_num = 16
  ctx.irq_num = mcu.TIM16_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB2ENR
  ctx.rcc_enabled_bit = RCC_APB2ENR_TIM16EN_Offset
  ctx.is_32bit = false
  ctx.is_break = true
  ctx.has_ccx[2-1] = false
  ctx.has_ccx[3-1] = false
  ctx.has_ccx[4-1] = false
  ctx.only_supports_upcounting = true

  return TIM_generic_setup(memory, ctx)
}

TIM17_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB2ENR_TIM17EN_Offset :: 18

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM17_base
  ctx.tim_num = 17
  ctx.irq_num = mcu.TIM17_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB2ENR
  ctx.rcc_enabled_bit = RCC_APB2ENR_TIM17EN_Offset
  ctx.is_32bit = false
  ctx.is_break = true
  ctx.has_ccx[2-1] = false
  ctx.has_ccx[3-1] = false
  ctx.has_ccx[4-1] = false
  ctx.only_supports_upcounting = true

  return TIM_generic_setup(memory, ctx)
}

TIM23_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB1HENR_TIM23EN_Offset :: 24

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM23_base
  ctx.tim_num = 23
  ctx.irq_num = mcu.TIM23_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB1HENR
  ctx.rcc_enabled_bit = RCC_APB1HENR_TIM23EN_Offset
  ctx.is_32bit = true
  ctx.is_break = false
  ctx.has_ccx[2-1] = true
  ctx.has_ccx[3-1] = true
  ctx.has_ccx[4-1] = true
  ctx.only_supports_upcounting = false

  return TIM_generic_setup(memory, ctx)
}

TIM24_setup :: proc(rawctx: rawptr) -> rawptr
{
  RCC_APB1HENR_TIM24EN_Offset :: 25

  memory := cast(^Memory)rawctx
  ctx := new(TIM_Context, memory.arena_allocator)
  ctx.tim = memory.TIM24_base
  ctx.tim_num = 24
  ctx.irq_num = mcu.TIM24_IRQn
  ctx.rcc_enabled_reg = &memory.RCC_base.APB1HENR
  ctx.rcc_enabled_bit = RCC_APB1HENR_TIM24EN_Offset
  ctx.is_32bit = true
  ctx.is_break = false
  ctx.has_ccx[2-1] = true
  ctx.has_ccx[3-1] = true
  ctx.has_ccx[4-1] = true
  ctx.only_supports_upcounting = false

  return TIM_generic_setup(memory, ctx)
}

TIM_generic_setup :: proc(memory: ^Memory, ctx: ^TIM_Context) -> rawptr
{
  // we can only do this because SCB_setup is before any TIMx_setup
  scb := memory.SCB_base
  vector_base := uintptr(memory.arena_base) + uintptr(scb.VTOR)
  ctx.irq_addr = cast(^#type proc "c"())(vector_base + uintptr(ctx.irq_num) * size_of(rawptr))

  // no timer has only one capture compare channel
  // either 0 or (>=2)
  ctx.has_ccx[0] = ctx.has_ccx[1]

  return ctx
}
