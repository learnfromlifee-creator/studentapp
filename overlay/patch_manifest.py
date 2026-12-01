p = 'android/app/src/main/AndroidManifest.xml'
s = open(p, encoding='utf-8').read()
if 'FineFixWidgetProvider' not in s:
    recv = '''
        <receiver android:name=".FineFixWidgetProvider" android:exported="true">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
            </intent-filter>
            <meta-data
                android:name="android.appwidget.provider"
                android:resource="@xml/finefix_widget_info" />
        </receiver>
'''
    s = s.replace('</application>', recv + '    </application>', 1)
s = s.replace('android:label="finefix_widget"', 'android:label="FineFix"')
open(p, 'w', encoding='utf-8').write(s)
print(s)

