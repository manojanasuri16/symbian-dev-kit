#include <avkon.hrh>
#include <aknnotewrappers.h>
#include "hellonative.h"
#include "hellonative.hrh"

void CHelloNativeAppUi::ConstructL()
    {
    BaseConstructL( EAknEnableSkin );
    iContainer = new ( ELeave ) CHelloNativeContainer;
    iContainer->SetMopParent( this );
    iContainer->ConstructL( ClientRect() );
    AddToStackL( iContainer );   // so it receives key events
    }

CHelloNativeAppUi::~CHelloNativeAppUi()
    {
    if ( iContainer )
        {
        RemoveFromStack( iContainer );
        delete iContainer;
        }
    }

void CHelloNativeAppUi::HandleCommandL( TInt aCommand )
    {
    switch ( aCommand )
        {
        case EEikCmdExit:
        case EAknSoftkeyExit:
        case EAknCmdExit:
            Exit();
            break;
        case EHelloNativeCmdTap:
            iContainer->Tap();
            break;
        case EHelloNativeCmdAbout:
            {
            CAknInformationNote* note = new ( ELeave ) CAknInformationNote;
            note->ExecuteLD( _L( "HelloNative 0.1.0" ) );
            }
            break;
        default:
            break;
        }
    }
