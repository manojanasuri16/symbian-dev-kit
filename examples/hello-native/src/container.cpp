#include <coemain.h>
#include <eikenv.h>
#include <e32std.h>
#include "hellonative.h"

void CHelloNativeContainer::ConstructL( const TRect& aRect )
    {
    CreateWindowL();
    SetRect( aRect );
    ActivateL();
    }

void CHelloNativeContainer::Tap()
    {
    iCount++;
    DrawNow();
    }

TKeyResponse CHelloNativeContainer::OfferKeyEventL( const TKeyEvent&, TEventCode aType )
    {
    if ( aType == EEventKey )   // any key counts as a tap
        {
        Tap();
        return EKeyWasConsumed;
        }
    return EKeyWasNotConsumed;
    }

void CHelloNativeContainer::Draw( const TRect& ) const
    {
    CWindowGc& gc = SystemGc();
    gc.Clear( Rect() );
    gc.UseFont( iEikonEnv->NormalFont() );
    gc.SetPenColor( KRgbBlack );
    gc.DrawText( _L( "Hello from native Symbian!" ), TPoint( 10, 40 ) );
    TBuf<32> line;
    line.Format( _L( "Taps: %d" ), iCount );
    gc.DrawText( line, TPoint( 10, 70 ) );
    gc.DiscardFont();
    }
