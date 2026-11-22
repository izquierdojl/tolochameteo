Name:           tolochameteo
Version:        @VERSION@
Release:        1%{?dist}
Summary:        Previsión y datos meteorológicos de AEMET
License:        Proprietary
URL:            https://github.com/izquierdojl/tolochameteo
BuildArch:      x86_64
Requires:       gtk3
Requires:       libblkid
Requires:       xz-libs
Requires:       geoclue2

%description
Aplicación de escritorio para consultar la previsión municipal,
los datos de estaciones y los mapas de radar de AEMET.

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}/opt/tolochameteo
cp -r %{_sourcedir}/build/linux/x64/release/bundle/. %{buildroot}/opt/tolochameteo/
mkdir -p %{buildroot}/usr/bin
ln -s /opt/tolochameteo/tolochameteo %{buildroot}/usr/bin/tolochameteo
install -Dm644 %{_sourcedir}/packaging/linux/tolochameteo.desktop %{buildroot}/usr/share/applications/tolochameteo.desktop
install -Dm644 %{_sourcedir}/packaging/linux/tolochameteo.png %{buildroot}/usr/share/icons/hicolor/1024x1024/apps/tolochameteo.png

%files
%defattr(-,root,root,-)
/opt/tolochameteo
/usr/bin/tolochameteo
/usr/share/applications/tolochameteo.desktop
/usr/share/icons/hicolor/1024x1024/apps/tolochameteo.png

%changelog
* Sun Nov 22 2026 izquierdojl <jlizquierdo@jlizquierdo.com> - @VERSION@-1
- Paquete inicial de TolochaMeteo.
