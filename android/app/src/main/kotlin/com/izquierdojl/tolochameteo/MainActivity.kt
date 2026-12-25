package com.izquierdojl.tolochameteo

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val canalActualizacion = "com.izquierdojl.tolochameteo/actualizacion"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, canalActualizacion)
            .setMethodCallHandler { llamada, resultado ->
                when (llamada.method) {
                    "puedeInstalar" -> resultado.success(puedeInstalar())
                    "pedirPermiso" -> resultado.success(pedirPermiso())
                    "abrirInstalador" ->
                        resultado.success(abrirInstalador(llamada.argument<String>("ruta")))
                    else -> resultado.notImplemented()
                }
            }
    }

    private fun puedeInstalar(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            packageManager.canRequestPackageInstalls()

    private fun pedirPermiso(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return true
        return abrir(
            Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:$packageName")
            )
        )
    }

    private fun abrirInstalador(ruta: String?): Boolean {
        val archivo = ruta?.let(::File)?.takeIf(File::isFile) ?: return false
        val uri = try {
            FileProvider.getUriForFile(this, "$packageName.actualizacion", archivo)
        } catch (_: IllegalArgumentException) {
            return false
        }
        return abrir(
            Intent(Intent.ACTION_VIEW)
                .setDataAndType(uri, "application/vnd.android.package-archive")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        )
    }

    private fun abrir(intencion: Intent): Boolean =
        try {
            startActivity(intencion)
            true
        } catch (_: ActivityNotFoundException) {
            false
        } catch (_: SecurityException) {
            false
        }
}
