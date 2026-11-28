// HelloNative: the four classes every S60 GUI app has.
#ifndef HELLONATIVE_H
#define HELLONATIVE_H

#include <aknapp.h>
#include <akndoc.h>
#include <aknappui.h>
#include <coecntrl.h>

const TUid KUidHelloNative = { 0xE0000002 };   // same as UID3 in the .mmp

// 1. The application: tells the framework its UID and creates the document.
class CHelloNativeApplication : public CAknApplication
    {
private:
    CApaDocument* CreateDocumentL();
    TUid AppDllUid() const;
    };

// 2. The document: owns the data (none here) and creates the AppUi.
class CHelloNativeDocument : public CAknDocument
    {
public:
    CHelloNativeDocument( CEikApplication& aApp ) : CAknDocument( aApp ) {}
private:
    CEikAppUi* CreateAppUiL();
    };

// 3. The control: the view the user sees. Draws text, counts key presses.
class CHelloNativeContainer : public CCoeControl
    {
public:
    void ConstructL( const TRect& aRect );
    void Tap();
private:
    void Draw( const TRect& aRect ) const;
    TKeyResponse OfferKeyEventL( const TKeyEvent& aKey, TEventCode aType );
    TInt iCount;
    };

// 4. The AppUi: handles menu commands and owns the control.
class CHelloNativeAppUi : public CAknAppUi
    {
public:
    void ConstructL();
    ~CHelloNativeAppUi();
private:
    void HandleCommandL( TInt aCommand );
    CHelloNativeContainer* iContainer;
    };

#endif
