# Declaration

This report is the work of four people. Each contributor did their own part, each part is their own
work, and each part is recorded below with the state it is actually in at the date of submission. The
design, the integration and this document as a whole are the work of the first contributor named.

**Mahmoud Khaled** took the larger part. He wrote the design package and the runbooks, built the
Windows servers and the firewall, integrated every subsystem on the final laboratory host, produced the
datasets the laboratory runs on, and wrote and assembled this report. His part is complete as design and
as documentation. The integration is partly delivered: two domain controllers are promoted with clean
replication across five naming contexts, eleven policy objects are applied with application control
still in audit mode, and the firewall and the intrusion detection service are built and running with
alerts observed on the wide-area interface. Firewall functional tests, application-control enforcement
and the timed recovery exercises have not been run, and the report says so wherever it reports them.
The two datasets are the strongest evidence in the project: both were generated or fetched on
2026-12-12, hashed file by file, and recorded with their versions, parameters and licences.

**Youssef Al-Sayed** built the Linux side: the four Linux servers and the Linux client, the electronic
medical record, the image archive and the patient portal on those servers, the hardening of those
hosts, the Linux backup pieces and the Ansible automation. His part is staged. The four machines were
built on a staging host, the image archive answered DICOM C-ECHO, C-FIND and C-STORE on TCP 4242 and
read the study back, and the playbooks are written and syntax-checked. None of it has been reproduced on
the final laboratory host and the playbooks have not been executed, so the Linux work is recorded as
`STAGED` and not as a measured result.

**Iprahim Said** built the cloud recovery site: the Azure network and security group, the virtual
machine, the immutable storage account with its retention and versioning policy, the monitoring alerts
and the cloud end of the tunnel. His part is provisioned and measured in part. The resources exist in
`spaincentral` with the approved size, the storage policy is in place, the alerts exist and the machine
is deallocated outside active work. The tunnel is not up and the database replica is not running, so
recovery has not been demonstrated.

**Mahmed Shaker** built the monitoring host and the evidence layer of this report: the siem01 base
machine, the Wazuh manager with its local decoder and rules, the architecture diagrams, the evidence
register, the results tables, the report quality review and the Gate 5 and Gate 6 runbook. His part is
staged. The host and the manager were built on a staging machine and the rules were checked in the rule
tester, while agent enrollment and a live alert have not been demonstrated.

Nothing in this report is copied from an outside source. Published sources are cited in the reference
list and in the body text wherever they are used, and the licence of each dataset is recorded with its
source in `team/data/data-manifest.md`. The clinical records were generated with Synthea, an
open-source synthetic patient generator released under Apache-2.0, and the medical images were obtained
from publicly available, fully anonymised DICOM datasets, the Orthanc sample dataset and the
LungCT-Diagnosis collection of The Cancer Imaging Archive under CC BY 3.0. No real patient data was used
at any stage, and any resemblance to real patients, staff or facilities is coincidental.

Signed: Mahmoud Khaled. Date: 2026-12-12.
