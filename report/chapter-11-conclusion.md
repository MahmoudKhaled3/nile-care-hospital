# Chapter 11 - Conclusion

Owner: Mahmoud Khaled. Date: 2026-12-12.

State: this chapter summarises what the project has and has not achieved. The design, the runbooks, the data and the policy set are complete. The implementation is partial: several subsystems are built and none of the nine test scenarios has produced a measured result, so the conclusion reports targets and staged work rather than achievements.

---

## 11.1 Summary of achievements

**The design is complete and internally consistent.** One design package fixes the segments, addresses, virtual networks, machine sizes, firewall matrix, port table, technology choices and risk register, and every other document in the project follows it rather than restating it. Four phase-zero decisions were taken and recorded with their reasons: the DICOM port, the portal path, the radiology authorisation group, and the cloud region with its machine size.

**The data the laboratory runs on exists and can be regenerated.** Ten synthetic patients were generated with a fixed seed on a recorded release of the generator, producing eighteen tables of clinical records, and two public anonymised imaging series were fetched from the archive's own interface. Both are hashed file by file, the versions and parameters are recorded, and one script reproduces the whole set. That is the strongest evidence in the project, because it is a result rather than a plan.

**The directory is real and healthy.** Two domain controllers are promoted, replication is clean across five naming contexts, address failover reports a normal state, and a clinical client has obtained a lease through the firewall relay. File services exist, with two open questions about share paths and unresolved identifiers that are recorded rather than papered over.

**The cloud recovery site is provisioned.** A network, a subnet, a security group, a machine and an immutable storage account exist, with the region and size the subscription actually permits and the machine deallocated when it is not in use.

**The security policies are written and mapped.** Eight policies tie each statement to the control that implements it and to the ISO and legal frameworks behind it, and each statement records whether that control is designed, built or evidenced.

**The build is documented well enough to repeat.** The runbooks, the work packages per gate and the Linux build kit mean a second person can rebuild the hosts and see the same checkpoints, which is what makes the staged work checkable rather than anecdotal.

## 11.2 Challenges and lessons learned

**Sizing is a design input, not an afterthought.** A host with 15.9 GB of usable memory cannot run nine virtual machines that provision 17.75 GB. The response was a concurrency cap, a phase schedule and a documented power policy. The lesson is that the memory budget and the power schedule have to be fixed before the first machine is built, because retrofitting them means rebuilding around them.

**Edition gates have to be checked before the build.** The clinical client was intended to run application control, which requires an edition the original image did not have. The downloaded media carried Education but not Enterprise, so the client became an unactivated Education image with a mandatory early enforcement test and a documented fallback. The lesson is that licensing-relevant facts belong in the design, not in the build notes.

**Distribution channels move.** The firewall distribution's classic image was retired in favour of a store installer that fetches the release at install time, which changed both the download step and the way the version is recorded. The lesson is to verify the download path and the published checksum at design time and to record the version after installation rather than assuming it.

**Hypervisor limits are real.** The hypervisor exposes a fixed number of virtual networks and a fixed number of adapters per machine, which forced a remap of the network plan and a check that the eight-adapter firewall actually fits. The lesson is to confirm the platform's limits before the design is frozen.

**Two recovery points describe two different failures.** Replication gives a fifteen-minute recovery point for the loss of a host; a nightly dump gives twenty-four hours for the loss of data through a mistake or an attack. Reporting both, and measuring them separately, is more useful than quoting a single number that hides the difference.

**A state number is not a content guarantee.** Replication state 4 says the service is healthy; it does not say the department shares hold the same files on both controllers, and in this build they do not. The lesson is to read health indicators as what they are and to inventory content separately.

**Evidence discipline is a requirement, not a courtesy.** A screenshot of a control in audit mode presented as enforcement, or a demonstration that damages real data, would invalidate the report. The project therefore separates configured from evidenced everywhere, and every chapter in this report says which of the two it is reporting.

**Automation that has never run is a plan.** Five playbooks are written and not one of them has executed against a host. Writing them well is worth something, but it is not the same as having run them, and the report says so in every place it mentions them.

## 11.3 Limitations

1. **Environment fidelity.** The segments are separate host-only networks because the hypervisor cannot tag frames, so the routing and filtering model is equivalent to a switched deployment while switch-level features are absent. The administrator host holds a single adapter on the management segment with a static route, which is how evidence is captured and how the management-origin tests are run.
2. **Licensing and product lifecycles.** The domain controllers run under a 180-day evaluation. The clinical client runs Windows 11 Education unactivated, which enforces application control but shows a watermark and limits personalisation; a mandatory early test has to demonstrate real enforcement before any enforcement evidence is accepted, with an Enterprise evaluation as the documented fallback.
3. **Resource-driven consolidation.** The secondary domain controller also serves files, because a dedicated file server would break the memory budget. A file-server compromise on that host therefore exposes directory services, which is why its hardening is stricter and interactive logon is restricted. The automation control node shares the SIEM host, and the SIEM is undersized for production at 4 GB.
4. **Service substitutions.** Updates are staged by deferral policy rather than a patch server. The vulnerability scanner is a limited-target commercial tool rather than an open-source scanner that would need a virtual machine the host cannot afford. The cloud tunnel uses a software endpoint because the managed gateway is a paid resource, and the domestic address on the laboratory side is a documented operational caveat.
5. **Testing scope.** Modalities, wireless and switching are simulated. The ransomware scenario exercises file screening, alerting and an immutable restore rather than real malware behaviour. Inbound remote-access testing is limited by the domestic router, and the report says where a test was run from the local side only.
6. **Compliance posture.** The laboratory holds only synthetic and public data, so the legal duties are written into policy and have not been exercised. Production adoption would require registration with the data protection authority, a data protection officer, and the cross-border decision that this report explicitly leaves open.
7. **Remote management.** The Windows automation connection runs unencrypted inside the segmented laboratory; production would require TLS on a different port. Configuration backup of the firewall is a manual monthly export because the community edition has no scheduled export.
8. **Measurement.** No test scenario has produced a result. Every recovery time, recovery point, vulnerability count and hardening delta in this report is a target, and the evidence registers name the files that do not exist yet.

## 11.4 Future work

- **Endpoint detection and response** on clients and servers, with automated containment instead of manual isolation.
- **Automated recovery**: health checks driving the address cutover and replica promotion, instead of a manual timed runbook.
- **Network access control** so that an unmanaged device cannot reach any internal segment regardless of the port it uses.
- **A clinical data interface**: an HL7 or FHIR import from the generator into the record system, replacing the current raw load and manual registration of demonstration patients.
- **An in-country recovery provider** registered with the data protection authority, replacing the student cloud tenancy before any real patient data exists.
- **Role separation on dedicated hardware**: a dedicated file server and a dedicated update server once a host with more memory is available, plus replication for the department shares.
- **Enterprise licensing and device management** so that application control baselines are managed centrally rather than by a local policy object.
- **A larger SIEM deployment** with clustered managers, longer retention and automated threat-intelligence feeds.
- **Completed measurement**: the nine scenarios executed on the final lab, with their evidence captured, which is the work that turns every target in this report into a result.

## 11.5 Closing statement

The project delivers a complete, internally consistent design for a segmented hybrid hospital infrastructure, the runbooks and work packages that make it buildable, the datasets that make it demonstrable, and the policies that make it governable. It does not yet deliver measurements, and it says so in every chapter rather than in a single caveat at the end. The remaining work is execution on the final host, and the checkpoints, commands and evidence files needed for that execution are already written down.
