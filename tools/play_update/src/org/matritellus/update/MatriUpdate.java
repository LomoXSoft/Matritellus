package org.matritellus.update;

import android.app.Activity;

import com.google.android.play.core.appupdate.AppUpdateInfo;
import com.google.android.play.core.appupdate.AppUpdateManager;
import com.google.android.play.core.appupdate.AppUpdateManagerFactory;
import com.google.android.play.core.appupdate.AppUpdateOptions;
import com.google.android.play.core.install.InstallState;
import com.google.android.play.core.install.InstallStateUpdatedListener;
import com.google.android.play.core.install.model.AppUpdateType;
import com.google.android.play.core.install.model.InstallStatus;
import com.google.android.play.core.install.model.UpdateAvailability;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.HashSet;
import java.util.Set;

/**
 * Google Play's own in-app updates (Play Core app-update), for the Google Play package only (the user, 12 Dec 2026,
 * through PublicarGooglePlay: «De acuerdo, que lo añada y ya irá en la próxima versión»). actualiza.gd asks check();
 * Play answers whether it has a newer version for this player. Installs that Play did not make (a cable or adb install)
 * get "not available" or a failure: the game says nothing then.
 */
public class MatriUpdate extends GodotPlugin {
	private AppUpdateManager manager;
	private AppUpdateInfo info;
	private InstallStateUpdatedListener listener;

	public MatriUpdate(Godot godot) {
		super(godot);
	}

	@Override
	public String getPluginName() {
		return "MatriUpdate";
	}

	@Override
	public Set<SignalInfo> getPluginSignals() {
		Set<SignalInfo> s = new HashSet<>();
		// availability (UpdateAvailability), the version code Play has, immediate allowed, flexible allowed
		s.add(new SignalInfo("update_info", Integer.class, Integer.class, Boolean.class, Boolean.class));
		s.add(new SignalInfo("update_failed", String.class));
		// a flexible update's install status (InstallStatus: 2 downloading, 11 downloaded, 5 failed, 6 canceled...)
		s.add(new SignalInfo("update_state", Integer.class));
		// what the player did in Play's update screen (Activity.RESULT_OK -1, RESULT_CANCELED 0, or 1 failed)
		s.add(new SignalInfo("update_result", Integer.class));
		return s;
	}

	private AppUpdateManager manager() {
		if (manager == null) {
			Activity a = getActivity();
			if (a == null) {
				return null;
			}
			manager = AppUpdateManagerFactory.create(a.getApplicationContext());
		}
		return manager;
	}

	@UsedByGodot
	public void check() {
		try {
			AppUpdateManager m = manager();
			if (m == null) {
				emitSignal("update_failed", "no activity");
				return;
			}
			m.getAppUpdateInfo()
				.addOnSuccessListener(i -> {
					info = i;
					emitSignal("update_info", i.updateAvailability(), i.availableVersionCode(),
						i.isUpdateTypeAllowed(AppUpdateType.IMMEDIATE), i.isUpdateTypeAllowed(AppUpdateType.FLEXIBLE));
				})
				.addOnFailureListener(e -> emitSignal("update_failed", String.valueOf(e)));
		} catch (Throwable t) {
			emitSignal("update_failed", String.valueOf(t));
		}
	}

	/** Play's update screen: immediate (Play takes the whole screen and restarts the game) or flexible (it downloads
	 *  while you play; complete() installs it). False if it could not be started. */
	@UsedByGodot
	public boolean start(boolean immediate) {
		try {
			AppUpdateManager m = manager();
			Activity a = getActivity();
			if (m == null || a == null || info == null) {
				return false;
			}
			int type = immediate ? AppUpdateType.IMMEDIATE : AppUpdateType.FLEXIBLE;
			if (!info.isUpdateTypeAllowed(type)) {
				return false;
			}
			if (!immediate && listener == null) {
				listener = (InstallState st) -> emitSignal("update_state", st.installStatus());
				m.registerListener(listener);
			}
			m.startUpdateFlow(info, a, AppUpdateOptions.newBuilder(type).build())
				.addOnSuccessListener(r -> emitSignal("update_result", r))
				.addOnFailureListener(e -> emitSignal("update_result", 1));
			return true;
		} catch (Throwable t) {
			emitSignal("update_failed", String.valueOf(t));
			return false;
		}
	}

	/** a flexible update downloaded: install it now (Play restarts the game) */
	@UsedByGodot
	public void complete() {
		AppUpdateManager m = manager();
		if (m != null) {
			m.completeUpdate();
		}
	}

	/** an immediate update left half way (the player went out and came back): Play's screen again, as Google asks */
	@Override
	public void onMainResume() {
		AppUpdateManager m = manager;
		Activity a = getActivity();
		if (m == null || a == null) {
			return;
		}
		m.getAppUpdateInfo().addOnSuccessListener(i -> {
			info = i;
			if (i.updateAvailability() == UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS
					&& i.isUpdateTypeAllowed(AppUpdateType.IMMEDIATE)) {
				m.startUpdateFlow(i, a, AppUpdateOptions.newBuilder(AppUpdateType.IMMEDIATE).build());
			} else if (i.installStatus() == InstallStatus.DOWNLOADED) {
				emitSignal("update_state", InstallStatus.DOWNLOADED);
			}
		});
	}

	@Override
	public void onMainDestroy() {
		if (manager != null && listener != null) {
			manager.unregisterListener(listener);
		}
	}
}
