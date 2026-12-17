* ============================================================================
* FoxPlus.h — Optional Header Constants & Convenience Macros for FoxPlus
* ============================================================================
* Note: SET UNICODE ON/OFF, SET LARGEDBF ON/OFF, SET PROTECTION ON/OFF,
* SYS(9240..9242), and VerifyProtection() are built directly into FoxPlus.fll
* and work natively without #INCLUDE!
* ============================================================================
#DEFINE WM_FOXPLUS_NOTIFY    0x8255
#DEFINE WM_FOXPLUS_TASKDONE  0x8256
#DEFINE UNICODE_ON            SET_UNICODE("ON")
#DEFINE UNICODE_OFF           SET_UNICODE("OFF")
#DEFINE LARGEDBF_ON           SET_LARGEDBF("ON")
#DEFINE LARGEDBF_OFF          SET_LARGEDBF("OFF")
#DEFINE PROTECTION_ON         SET_PROTECTION("ON")
#DEFINE PROTECTION_OFF        SET_PROTECTION("OFF")
