
package PKG_FUNCS;
    function automatic void F_DEL_CONTROL( ref string s );
        for ( int i=0; i<s.len(); i++ ) begin
            if ( s.getc(i)<32 ) s.putc( i, " " );
        end
    endfunction
    function automatic void F_DEL_COMMENT( ref string s );
        for ( int i=0; i<s.len(); i++ ) begin
            if ( s.getc(i) == "#" ) begin
                s = s.substr( 0, i-1 );
                break;
            end
        end 
        for ( int i=1; i<s.len(); i++ ) begin
            if ( s.getc(i-1) == "/" && s.getc(i) == "/" ) begin
                s = s.substr( 0, i-2 );
                break;
            end
        end 
    endfunction

endpackage :PKG_FUNCS
