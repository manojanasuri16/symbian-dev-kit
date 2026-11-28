#include <eikstart.h>
#include "hellonative.h"

CApaDocument* CHelloNativeApplication::CreateDocumentL()
    {
    return new ( ELeave ) CHelloNativeDocument( *this );
    }

TUid CHelloNativeApplication::AppDllUid() const
    {
    return KUidHelloNative;
    }

CEikAppUi* CHelloNativeDocument::CreateAppUiL()
    {
    return new ( ELeave ) CHelloNativeAppUi;
    }

LOCAL_C CApaApplication* NewApplication()
    {
    return new CHelloNativeApplication;
    }

GLDEF_C TInt E32Main()
    {
    return EikStart::RunApplication( NewApplication );
    }
