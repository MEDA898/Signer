#import <Foundation/Foundation.h>
#include <cstdio>
#include <exception>
#include "zsign.h"

extern "C" int sign_app_folder(const char* folder,
                               const char* p12,
                               const char* password,
                               const char* prov,
                               const char* bundleId,
                               char* errBuf,
                               int errLen) {
    try {
        ZSignAsset zsign;
        if (!zsign.Init(p12, password, prov, "", "", true)) {
            snprintf(errBuf, errLen, "Ошибка сертификата или профиля (.p12 / .mobileprovision)");
            return -1;
        }
        if (!zsign.SignFolder(folder, bundleId, "", true)) {
            snprintf(errBuf, errLen, "Ошибка подписи приложения (zsign)");
            return -2;
        }
        return 0;
    } catch (std::exception& e) {
        snprintf(errBuf, errLen, "%s", e.what());
        return -3;
    } catch (...) {
        snprintf(errBuf, errLen, "Неизвестная ошибка zsign");
        return -4;
    }
}
