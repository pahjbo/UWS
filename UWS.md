# Acknowledgements {#acknowledgements -}

The need for the UWS pattern was inspired by AstroGrid's Common
Execution Architecture and particularly by discussions with Noel
Winstanley. The ideas about statefulness are distilled from debates in
the Global Grid Forum in respect of the Open Grid Services
Infrastructure that was the fore-runner of Web Services Resource
Framework. The REST binding came initially from suggestions by Norman
Gray. Enhancements introduced in version 1.1 were as a result of
feedback from implementors, particularly Pat Dowler, Dave Morris, Mark
Taylor, Petr Škoda and Kristin Riebe.

# [Introduction (informative)]{#Introduction}

The Universal Worker Service (UWS) pattern defines how to build
*asynchronous*, *stateful*, *job-oriented* services (the italicised
terms are defined in sub-sections of this introduction). It does so in a
way that allows for wide-scale reuse of software and support from
software toolkits.

Section [[#UWSpattern](#UWSpattern)]{.xref} of this document describes
the pattern and lists the aspects that are common to all its
applications. Any such application would involve a service contract that
embodies the pattern and fixes the issues left undefined in the pattern
itself (see section [[#JDL](#JDL)]{.xref}). The contract might include
the XML schemata which form a \"job description language\" or JDL for
the application, or simply a description of the input parameters for the
service which are conveyed via typical HTML form encodings. It is
intended that each such contract cover a family of related applications,
such that the implementations may be widely reused.

Section [4](#ApplicationsOfUWS) outlines several possible applications
of the pattern. These use-cases may be expanded into full IVOA standards
that are siblings of the current document.

Section [5](#SynchronousService){.xref} describes the preferred method
of creating a synchronous facade to a UWS system.

## [Synchronous, stateless services]{#SynchronousStateless}

Simple web services are *synchronous* and *stateless*. Synchronous means
that the client waits for each request to be fulfilled; if the client
disconnects from the service then the activity is abandoned. *Stateless*
means that the service does not remember results of a previous activity
(or, at least, the client cannot ask the service about them).

Synchronous, stateless services work well when two criteria apply.

1.  The length of each activity is less than the "attention span" of the
    connection.

2.  The results of each activity are compact enough to be easily passed
    back to the client via the connection on which the request was made
    (and possibly pushed back to the service as parameters of the next
    activity).

There are various limits to the attention span.

- HTTP assumes that the start of a reply quickly follows its request,
  even if the body of the reply takes a long time to stream. If the
  service takes too long to compute the results and to start the reply,
  then HTTP times out and the request is lost.

- A client runs on a computer which will not stay on-line indefinitely.

- A network with finite reliability will eventually break communications
  during an activity.

- A service is sometimes shut down for maintenance.

Synchronous, stateless services, in short, do not scale well. The
following examples illustrate situations in the VO in which synchronous,
stateless services are inadequate.

1.  An ADQL \[[std:adql](#std:adql)\] service gives access to a large
    object-catalogue. Most queries run in less than a minute, but some
    legitimate queries involve a full-table traverse and take hours or
    days. The service needs to run these special cases in a low-priority
    queue.

2.  An object-finding service runs the SExtractor
    \[[sextractor](#sextractor)\] application on a list of images.
    Normally, the list is short and the request is quickly satisfied.
    Occasionally, a list of 10,000 images is sent in the expectation
    that the work will be finished over the weekend.

3.  A cone-search \[[std:scs](#std:scs)\] request on a rich catalogue
    raises 10,000,000 rows of results, but the client is connected via a
    slow link and cannot read all the results in a reasonable time. The
    client needs the service to send the results into storage over a
    faster link. This could mean sending them to VOSpace
    \[[std:vospace](#std:vospace)\], or simply holding them temporarily
    at the service until the user can retrieve them on a fast link. UWS
    provides a pattern for doing the latter.

4.  An ADQL service allows users to save query results into new tables
    such that they can be the target of later queries. However, space is
    limited and the results tables can only be kept for a short time.
    The client and service negotiate the lifetime of the results tables.

5.  A service performs image stacking on a list of fields. Each field
    can be processed by a synchronous service but the list is long and
    the user wants to retrieve the results of the early fields before
    the last fields are processed.

## [Asynchronous and stateful services]{#AsynchronousServices}

Services can be made to scale better by making them *asynchronous* and
*stateful*. Asynchronous means that a client makes two or more separate
requests to the service in the course of one activity, and that the
client and service may be disconnected, possibly for days or more, in
between those requests. Stateful means that the service stores state
information about the activity and the client addresses requests to this
state.

Web services that are asynchronous are almost always stateful. Most of
the special extra arrangements for asynchronous activities are actually
managing the state of the activity.

There is an important class of stateful services where the state is
peculiar to one job or session and the job is "owned" by one user.
These, for the purpose of this document, are called *job-oriented*
services. There are stateful services that are not job-oriented (e.g. a
service managing a shared, client-writeable DB table), but UWS does not
apply to these.

For the purpose of this discussion, let the term *job* refer to the work
specified by the JDL instructions and the term *resource* refer to the
state of the job as recorded by the service. Both have a finite
duration. The *lifetime* of the resource -- i.e. the time from inception
until the service forgets the state -- is generally finite and must be
at least as long the duration of the job.

## [Job description language, service contracts and universality]{#JDL}

Consider the web-service operation that starts off a job. This operation
must express what is to be done in the activity: it must carry
parameters in some form.

The parameters may be expressed as a list. For example, a cone search
service takes a list of three parameters: RA, DEC, RADIUS.
Alternatively, the parameters may be arranged as an XML document (e.g.
CEA \[[harrison05](#harrison05)\]). The rules for setting and arranging
the parameters for a job are called the *Job-Description Language*
(JDL).

The combination of the UWS pattern, a JDL and details of the job state
visible to the client defines a service contract. Changing the JDL
changes the contract. Thus, it is not meaningful to "implement UWS" in
isolation; any implementation standard must specify the rest of the
contract.

If the JDL is very general, a single service-contract can be reused for
many kinds of service. AstroGrid's
CEA\[[harrison05](#harrison05)\]exploits this: one JDL covers all
services offering parameterised applications and even ADQL services. In
the limit, a sufficiently-general JDL turns a specialized worker service
into a universal worker service.

## [UWS in the IVOA Architecture]{#IVOARCH}

![ivoa architectures](ivoaarchitecture.png)

With the IVOA Architecture above, UWS is a VO infrastructure standard,
being used by other standards and services to enable the development of
VO applications managing asynchronous and stateless execution of jobs on
VO services. Examples of such jobs include the case where the response
must be computed, and that computation time takes longer than the normal
expectation in an interactive web session. Additionally the UWS pattern
allows a simple form of data sharing of the results of a job that is
suitable for \"workflow\" situations and can be used by Data Access
Services (currently Table Access Protocol \[[std:tap](#std:tap)\], but
potentially by other DAL standards). It utilizes IVOA standards for
security \[[std:ssoauth](#std:ssoauth)\] if it is desired that a
non-public UWS be created.

# [Universal Worker Service Pattern (normative)]{#UWSpattern}

## [Objects within a UWS]{#UWSObjects}

A UWS consists logically of a set of objects that may be read and
written to in order to control jobs. The objects are represented by
elements within the XML schema detailed in
[[#UWSSchema](#UWSSchema)]{.xref}. In a REST binding, these objects are
addressed as distinct web-resources each with its own URI.

The following sub-sections explain the semantics of the objects. The UML
diagram below shows the relationships more succinctly.

![UWS Objects Class
Diagram](Class_Diagram__UWS__UWSObjects.png){#graphics2 width="460"
height="390"}

### [Job list]{#Joblist}

The Job List is the outermost object: it contains all the other objects
in the UWS. The immediate children of the job list are Job objects (see
next sub-section).

The job list may be read to find the extant jobs.

The job list may be updated to add a new job.

The job list itself does not allow jobs to be deleted. Instead, when a
job is destroyed by an action on its job object, then the list updates
itself accordingly.

### [Job]{#Job}

A Job object contains the state of one job. The state is a collection of
other objects. Each Job contains:

- Exactly one Execution Phase.

- Exactly one Execution Duration.

- Exactly one Destruction Time

- Zero or one Quote.

- Exactly one Results List.

- Exactly one Owner.

- Zero or one Run Identifier.

- Zero or one Error.

In addition a job has a number of other properties (e.g. creationTime)
which are set automatically by the UWS and are not able to be directly
manipulated by the client, hence are not represented as separate object.

### [Execution Phase]{#ExecutionPhase}

The job is treated as a state machine with the Execution Phase naming
the state (labelled simply as \"Phase\" in the UML diagram above). The
phases are:

- PENDING: the job is accepted by the service but not yet committed for
  execution by the client. In this state, the job quote can be read and
  evaluated. This is the state into which a job enters when it is first
  created.

- QUEUED: the job is committed for execution by the client but the
  service has not yet assigned it to a processor. No Results are
  produced in this phase.

- EXECUTING: the job has been assigned to a processor. Results may be
  produced at any time during this phase.

- COMPLETED: the execution of the job is over. The Results may be
  collected.

- ERROR: the job failed to complete. No further work will be done nor
  Results produced. Results may be unavailable or available but invalid;
  either way the Results should not be trusted.

- ABORTED: the job has been manually aborted by the user, or the system
  has aborted the job due to lack of or overuse of resources.

- UNKNOWN: The job is in an unknown state.

- HELD: The job is HELD pending execution and will not automatically be
  executed (cf, PENDING)

- SUSPENDED: The job has been suspended by the system during execution.
  This might be because of temporary lack of resource. The UWS will
  automatically resume the job into the EXECUTING phase without any
  intervention when resource becomes available.

- ARCHIVED: At destruction time the results associated with a job have
  been deleted to free up resource, but the metadata associated with the
  job have been retained. [This is an alternative that the server may
  choose in contrast to completely destroying all record of the job to
  allow a longer historical record of the existence of the job to be
  kept that would otherwise be the case if limited result storage
  resources forces destruction.]{.text}

A successful job will normally progress through the PENDING, QUEUED,
EXECUTING, COMPLETED phases in that order. At any time before the
COMPLETED phase a job may either be ABORTED or may suffer an ERROR. If
the UWS reports an UNKNOWN phase, then all the client can do is re-query
the phase until a known phase is reported. A UWS may place a job in a
HELD phase on receipt of a PHASE=RUN request if for some reason the job
cannot be immediately queued - in this case it is the responsibility of
the client to request PHASE=RUN again at some later time. The state
diagram below represents these states, where the blue transitions are
ones that can be initiated by the client, and the black transitions are
ones that the server may make.

![UWS state diagram](UWSStates.png)

### [Execution Duration]{#ExecutionDuration}

An Execution Duration object defines the duration for which a job shall
run. This represents the "computation time" that a job is to be allowed,
although because a specific measure of CPU time may not be available in
all environments, this duration is defined in real clock seconds. An
execution duration of 0 implies unlimited execution duration.

When the execution duration has been exceeded the service should
automatically abort the job, which has the same effect as when a manual
"Abort" is requested.

Specifically, when a job is aborted:

- if the job is still executing, the execution is aborted.

- any previously generated results of the job are retained.

When a job is created, the service sets the initial execution duration.
The client may write to an Execution Duration to try to change the
job\'s cpu time allocation. The service may forbid changes, or may set
limits on the allowed execution duration.

### [Destruction Time]{#DestructionTime}

The Destruction Time object represents the instant when the job shall be
destroyed. The Destruction Time is an absolute time.

Destroying a job implies:

- if the job is still executing, the execution is aborted.

- any results from the job are destroyed and storage reclaimed.

- the service forgets that the job existed.

The Destruction Time should be viewed as a measure of the amount of time
that a service is prepared to allocate storage for a job -- typically
this will be a longer duration that the amount of CPU time that a
service would allocate.

When a job is created the service sets the initial Destruction Time. The
client may write to the Destruction Time to try to change the life
expectancy of the job. The service may forbid changes, or may set limits
on the allowed destruction time. If there is no destruction time set by
the service then this should be indicated in the job XML as an
[xsi:nil]{.xmlelement} element and as a null string in the returned
value for the resource.

### [Quote]{#Quote}

A Quote object predicts when the job is likely to complete. The
intention is that a client creates the same job on several services,
compares the quotes and then accepts the best quote. From the server
perspective it is possible to indicate that a job will not be run by
specifying a Quote that is greater than the Destruction time.

Quoting for a computational job is notoriously difficult. A UWS
implementation should provide a quote object, in order that the
two-phase committal of jobs be uniform across all UWS, but it may supply
a "don\'t know" answer for the completion time, indicated by an XML
[xsi:nil]{.xmlelement} element in an XML representation of the quote
object.

### [Error]{#Error}

The error object gives a human-readable error message for the underlying
job. This object is intended to be a detailed error message, and
consequently might be a large piece of text such as a stack trace. When
there is an error running a job, a summary of the error should also be
given using the optional errorSummary element of the Job element.

### [Owner]{#ownerId}

The owner object represents the identifier for the creator of the job.
This object will not exist for all invocations of a UWS conformant
protocol, but only in cases where the access to the service is
authenticated as discussed more thoroughly in section
[[#security](#security)]{.xref}.

### [RunId]{#runId}

The RunId object represents an identifier that the job creator uses to
identify the job. Note that this is distinct from the Job Identifier
that the UWS system itself assigns to each job. The UWS system should do
no parsing or processing of the RunId, but merely pass back the value
(if it exists) as it was passed to the UWS at job creation time. In
particular it may be the case that multiple jobs have the same RunId, as
this is a mechanism by which the calling process can identify jobs that
belong to a particular group. The exact mechanism of setting the RunId
is not specified here, but will be part of the specification of the
protocol using the UWS pattern.

### [Results List]{#ResultsList}

The Results List object is a container for formal results of the job.
Its children may be any objects resulting from the computation that may
be fetched from the service when the job has completed.

Reading the Results List itself enumerates the available or expected
result objects.

The children of the Results List may be read but not updated or deleted.
The client cannot add anything to the Results List.

### [Parameter List]{#ResultsList2}

The Parameter List is an enumeration of the Job parameters. The form
that the parameters take will depend on the JDL of the implementing
service - for instance if the JDL is expressed as a single XML document,
then there would be a single \"parameter\" that was that XML document.
For services where the JDL consists of a list of name/value pairs
(typical of the standard IVOA \"simple\" access protocols), then these
would naturally be expressed in the parameter list. Each parameter value
may be expressed either directly as the content of the parameter
element, or the value expressed \"by reference\", where there returned
parameter value is a URL that points to the location where the actual
parameter value is stored.

A particular implementation of UWS may choose to allow the parameters to
be updated (but not created) after the initial job creation step, whilst
the PHASE is in the PENDING state. It is up to the individual
implementation to specify exactly how these parameters may be updated,
but good practice (in the REST binding) would be to choose one of the
following options.

1.  HTTP POST an *application/x-www-form-urlencoded* parameter name,
    value pair to either
    1.  /{jobs}/{job-id}
    2.  /{jobs}/{job-id}/parameters
2.  HTTP PUT the parameter value to
    /{jobs}/{job-id}/parameters/(parameter-name)

Additionally a particular implementation of UWS may allow the \"job
control\" parameters (see section [[#jobcontrol](#jobcontrol)]{.xref})
to be specified as part of the JDL. If doing this then the
implementation must document the possibility and must use the standard
parameter names (which may cause a conflict with parameters in the JDL,
which is one of the reasons for the two stage job creation pattern of
UWS).

## [The REST Binding]{#RESTbinding}

In order to create a usable service the objects discussed in the section
above must be exposed in a particular interface which can be addressed
over a particular transport mechanism - this combination is known as a
\"binding\". In this version of the UWS pattern only a REST
(Representational State Transfer) style binding
\[[fielding00](#fielding00)\]is presented, however, future versions of
this document may add other bindings. It should be noted that REST is
based on HTTP \[[std:http](#std:http)\] and as such the REST binding
inherits standard HTTP behaviours. In particular it should be noted that
the REST binding makes use of HTTP status codes to control the behaviour
of the client, especially the \"300\" class redirection codes to ensure
that the client requests particular resources after state changing
operations. If a request is made to a resource that does not exist (e.g.
an non-existent job-id) then a 404 error should be returned, or if a
request is made that is illegal for the current state of the UWS then a
403 status should be returned. If for some reason there is a complete
failure in the underlying UWS machinery then a 500 \"internal server
error\" status should be returned. However individual job failures are
indicated by setting the appropriate parts of the job representation to
error statuses and a request for the individual job object
representation at /{jobs}/{job-id} should have a normal 200 status code
response.

### [Resources and URIs]{#resourceuri}

In a REST (Representational State Transfer) binding of UWS, each of the
objects defined above is available as a web resource with its own URI.
These URIs must form a hierarchy as shown in the table below:

+------------------------------------+-----------------------+----------------------------------+
| URI                                | Description           | Representation                   |
+====================================+=======================+==================================+
| /{jobs}                            | the Job List          | the [\<jobs\>]{.xmlelement}      |
|                                    |                       | element in the UWS schema        |
+------------------------------------+-----------------------+----------------------------------+
| /{jobs}/{job-id}                   | a Job                 | the [\<job\>]{.xmlelement}       |
|                                    |                       | element in the UWS schema\       |
+------------------------------------+-----------------------+----------------------------------+
| /{jobs}/{job-id}/phase             | the Phase of job      | One of the fixed strings         |
|                                    | {job-id}              |                                  |
+------------------------------------+-----------------------+----------------------------------+
| /{jobs}/{job-id}/executionduration | the maximum execution | Integer number of seconds.       |
|                                    | duration of {job-id}  |                                  |
+------------------------------------+-----------------------+----------------------------------+
| /{jobs}/{job-id}/destruction       | the destruction       | \[[std:iso8601](#std:iso8601)\]. |
|                                    | instant for {job-id}  | If no destruction time then      |
|                                    |                       | return empty string.             |
+------------------------------------+-----------------------+----------------------------------+
| /{jobs}/{job-id}/error             | any error message     | any representation appropriate   |
|                                    | associated with       | to the implementing service      |
|                                    | {job-id}              |                                  |
+------------------------------------+-----------------------+----------------------------------+
| /{jobs}/{job-id}/quote             | the Quote for         | \[[std:iso8601](#std:iso8601)\]  |
|                                    | {job-id}              | If no quote available then       |
|                                    |                       | return empty string.             |
+------------------------------------+-----------------------+----------------------------------+
| /{jobs}/{job-id}/results           | any results of the    | the [\<results\>]{.xmlelement}   |
|                                    | job {job-id}          | element in the UWS schema.       |
+------------------------------------+-----------------------+----------------------------------+
| /{jobs}/{job-id}/parameters        | any parameters for    | the                              |
|                                    | the job {job-id}      | [\<parameters\>]{.xmlelement}    |
|                                    |                       | element in the UWS schema.       |
+------------------------------------+-----------------------+----------------------------------+
| /{jobs}/{job-id}/owner             | the owner of the job  | an appropriate identifier as     |
|                                    | {job-id}              | discussed in section             |
|                                    |                       | [[#security](#security)]{.xref}  |
+------------------------------------+-----------------------+----------------------------------+

The service implementer is free to choose the names given in parentheses
above, i.e. the root of the URI tree, and the form that the job
identifier takes (though note that it should be a legal URI path
element) - the other names are part of the UWS standard.

The URI for the Job List, in its absolute form is the root URI for the
whole UWS. This URI should be given as the access URL in the UWS
registration.

The string representation of instants of time follow
\[[std:iso8601](#std:iso8601)\] with the following additional
constraints;

1.  A character \'T\' must be used to separate the date and the time.
2.  Times must be expressed in the UTC timezone, and this is signified
    with the \'Z\' timezone designator.

#### [Determining the Protocol Version]{#versioning}

A client may determine the UWS protocol version of the server using VOSI
mechanisms (see \[[std:vosi](#std:vosi)\] and
\[[std:stdregext](#std:stdregext)\]) where the standardID has the value
[ivo://ivoa.net/std/UWS#rest-1.1]{.xmlelement} for the REST interface of
UWS 1.1 as defined in this document. UWS 1.0 did not explicitly define
the standardID to be used, but if desired to use VOSI mechanisms with an
existing 1.0 server then the above standardID with \"1.1\" replaced by
\"1.0\" should be used.

In addition it is possible for a client to examine the version attribute
on the topmost element that is returned in the UWS xml responses at
/{jobs} and /{jobs}/{job-id}. Note that although this version attribute
is marked as \"optional\" in the schema (for maintaining formal
backwards compatibility), a UWS 1.1 compliant server must set the
attribute value to \"1.1\" so that a client may deduce that absence of
the attribute implies that it is communicating with a UWS 1.0 compliant
server.

#### [Blocking Behaviour]{#blocking}

UWS 1.1 introduces blocking behaviour where the server may defer
returning the result of a request (i.e. block) under certain
circumstances. The purpose of this functionality is to allow the client
to be able to do a \"slow poll\" of the Job status whilst the job is
running. The advantage for the client is that it can know almost
immediately when a job has results without having to execute polling
with a very short timescale - this also has advantages for the server in
terms of reduced network traffic. The blocking behaviour is restricted
to the ` /{jobs}/{job-id} `endpoint, and is invoked by adding a `?WAIT`
query parameter to the GET request to that endpoint. When the server
receives such a request it should not return a response (i.e. it should
block) until there is some significant change in the job status, which
means that, at a minimum, it must return when the Job Phase changes. The
server, however, may block only when in one of the \"active\" phases
(PENDING, QUEUED or EXECUTING), and otherwise must return immediately,
even if a blocking request is made, to avoid the possibility of a client
waiting indefinitely. The `?WAIT` query parameter must be assigned an
integer value e.g. `?WAIT=60` which is be interpreted as a maximum time
to block in seconds - in this case the server must return after the
given value of seconds whether there has been a significant change of
Job status or not. A `?WAIT=-1` should be interpreted as block
indefinitely until Job status change.

The server must support an additional mechanism which uses a ?PHASE
query parameter to avoid any possible race conditions where the job has
changed PHASE from what the client last polled before issuing a blocking
request. If the client uses a ?PHASE query parameter in the blocking
request e.g. `/{jobs}/{job-id}?WAIT=30&PHASE=QUEUED` then the server
must return immediately (i.e. not block intentionally) if the PHASE is
not in specified state.

As one of the primary goals of UWS is to provide support for long
running processes that might outlive the typical TCP connection timeouts
(see section [[#Introduction](#Introduction)]{.xref}), a UWS server
should respond to a blocking request within the typical TCP connection
timeout even when an indefinite wait time has been specified. In
addition the UWS server may impose a maximum blocking time (which it
does by simply returning when this time is reached whatever the request)
if it detects that it is running out of resouces because of a high load
imposed by a large number of clients - i.e. a client must not assume
that the server will definitely block unitl there is a PHASE change, it
may return earlier.

A client that is UWS1.1 compliant should also be aware that it will
receive immediate responses if it attempts to perform this operation on
a UWS 1.0 server.

 

### [Representations of resources]{#d1e603}

Each of the UWS objects is mapped to a resource URI as detailed in the
table above, and for each URI, a HTTP GET fetches a representation of
that resource. In general where an object is a container for other
objects (Job List, Job, Result List, Parameter List) then an XML
representation of the object should be returned, otherwise for simple
atomic types (Quote, Execution Duration etc.) a textual (mime type
\"text/plain\") representation should be returned. The XML schema for
the various objects described above is detailed in appendix
[[#UWSSchema](#UWSSchema)]{.xref} of this specification. This schema is
the definitive description of the exact form of the XML returned by a
UWS and must not vary between implementations.

HTTP allows multiple representations of a resource distinguished by
their MIME types and selected by the HTTP \"Accept\" headers of a GET
request. A UWS implementation can exploit this to support both web
browsers and rich clients in the same tree of resources. Although the
default behaviour is to return XML, a UWS could return HTML or XHTML to
clients that accept these types. These clients are assumed to be web
browsers and the UWS is generating its own user interface. The HTML
interface generated should allow full control of the UWS via the use of
HTML forms and appropriate links.

Clients which are assumed to be part of remote applications that drive
UWS without showing the details to their users should accept only
\"application/xml,text/plain\". A UWS must therefore return XML
representations of the resources in preference to the HTML
representation. A technique that may be used to always return XML that
modern browsers can transform on the client-side to HTML is via the
[\<?xml-stylesheet ?\>]{.xmlelement} processing instruction, which can
be used to point to a suitable XSL resource to perform the
transformation.

More detail for some of the UWS objects is provided below.

#### [Job List]{#jobList}

The representation of the Job List is a list
[ShortJobDescription]{.xmlelement} type, which consists of a link to an
existing job as well as optional runId (section
[[#runId](#runId)]{.xref}) and ownerId (section
[[#ownerId](#ownerId)]{.xref}) elements. The service should return a
list (which may be empty) of all the jobs (except for jobs in the
\"ARCHIVED\" phase for backward compatibility) that the client can see
in the current security context (see section
[[#security](#security)]{.xref}), however large the number of jobs. In
order possibly to reduce such a large number of jobs in the job list,
the server should respond to a request from the client to filter the
jobs shown by using URL query parameter on the PHASE for example

``` {xml:space="preserve"}
/{jobs}?PHASE=EXECUTING
```

would list only the jobs in an EXECUTING state. If the PHASE filtering
parameter is repeated, then the service should list all the jobs in the
union of the repeated PHASEs. The only way to list any jobs in the
\"ARCHIVED\" phase is to use this mechanism.

Other filters based on time base propertied of a job that that server
should recognise on the job list are

- `/{jobs}?AFTER=2014-09-10T10:01:02.000Z` The server should only list
  jobs with creationTimes after the given
  \[[std:iso8601](#std:iso8601)\] date and time in UTC.
- `/{jobs}?LAST=100` The server should list only the given number (an
  integer greater than 0) of most recent jobs ordered by descending
  creationTimes.

If multiple filters are specified by the client, then the server should
return a jobs list which is the result of a logical AND of the various
filter conditions. A server may use the LAST filter in a 303 redirection
response if it is desired to limit the size of the default returned list
after operations that result in a return to the job list (see section
[[#RESTbinding](#RESTbinding)]{.xref}). The size of the returned list
should be large enough that all active jobs are likely to be returned. A
client can deduce that there might be further jobs in the job list by
parsing this returned URL.

#### [Job]{#jobobj}

The representation of a Job is as specified by the
[\<job\>]{.xmlelement} element in the UWS schema as detailed in appendix
[[#UWSSchema](#UWSSchema)]{.xref}. An example of such a job instance is
shown below

```{.xml include="UWSJobInstance.xml"}
```



The [\<job\>]{.xmlelement} element has placeholders of all of the
standard UWS objects, and in addition there is a
[\<uws:jobinfo\>]{.xmlelement} element which can be used by
implementations to include any extra information within the job
description.

#### [Results List]{#resultList}

The representation of a Results List is a list of
[ResultReference]{.xmlelement} types, which consist of links to the
actual resources which are the results as well as optional size and
mime-type attribute which may be used to indicate result properties
before actually fetching the result. The linked resources may have any
URI and any MIME type. A sensible default for their URIs is to make them
children of /{jobs}/{job-id}/results, but this is not required. It may
sometimes be easier for a service implementer to point to a resource on
some web server separate from that running the UWS. Therefore, a client
must always parse the Results List to find the results. Each result in a
result list must be given a unique identifier. Where a protocol applying
UWS specifies standard results it must do so fixing the identifier for
those results and fixing the result URIs, however the UWS must still
return a valid Results List at /{jobs}/{job-id}/results, even though in
this case the identifiers and URIs could be precomputed by the client.

#### [Parameters List]{#d1e1353}

The representation of the parameters list is a list of
[\<parameter\>]{.xmlelement} elements. Each of these elements can either
represent the value of the parameter directly, where the content of the
element is a textual representation of the parameter, or in the case
where the parameter value cannot be represented legally within XML (e.g.
the parameter is a binary type such as a FITS file) then the content of
the parameter is a URL to the parameter value - to indicate this case
the attribute byReference is set to \"true\".

#### [Error]{#d1e1556}

When an error occurs in a job the UWS must signal this at a minimum by
setting the PHASE to error. In addition the
[\<errorSummary\>]{.xmlelement} element, giving a brief summary of the
error, should be included within the [\<job\>]{.xmlelement} element. The
UWS may include a more detailed error message for example an execution
log or stack trace by providing such a resource at the
/{jobs}/{job-id}/error URI. It is the responsibility of the implementing
service to specify the form that such an error message may take.

### [State changing requests]{#jobcontrol}

Certain of the UWS\' resources accept HTTP POST and DELETE messages to
change the state of the service -- This is the fundamental way that a
client controls the execution of a job. In most of the cases where a job
sub-object is set the response will have a http 303 "See other" status
and a Location header that points back to the main job summary obtained
at the [/{jobs}/{job-id} URI. The job summary contains the values of (or
links to) all the UWS objects within the returned XML (or XHTML). This
mode of operation was chosen (as opposed to returning only the
sub-object being altered) as it makes for a more natural user interface
-- especially in the case of the XHMTL interface. A client that wants to
obtain only the value of a particular sub-object can at any time request
that sub-object with a HTTP GET.]{style="font-weight: medium"}

#### [Creating a Job]{#jobCreation}

POSTing a request to the Job List creates a new job (unless the service
rejects the request). The response when a job is accepted must have code
303 "See other" and the Location header of the response must point to
the created job. The response when the job is rejected should be a HTTP
403 Forbidden status style response.

This initial POST will in most cases carry parameters for the protocol
that is using the UWS pattern, as detailed in
[[#ApplicationsOfUWS](#ApplicationsOfUWS)]{.xref} .In addition for the
initial post may contain job control parameters if allowed by the
implementing protocol (i.e. if UWS job control parameter names do not
clash with the implementing protocol parameters). One use of this
facility might be to have the job placed into a potentially running
state by adding ?PHASE=RUN query part to the job creation URL.

#### [Inline Parameters]{#d2e1612}

The JDL may allow parameter values to be uploaded in-line - in this case
the UWS should accept the parameter content as multipart/form-data
encoded in the POST with the formal value of the parameter being a
\"byReference\" type using the special URI scheme \"param\" with the
path part of the URI matching the name attribute of the
multipart/form-data encoding content part. The content of such an
in-line parameter should be made available as part of the job resource
tree at /{jobs}/{job-id}/parameters/{parameter-name}, and then described
as a \"byReference\" parameter in the [\<job\>]{.xmlelement} XML
description.


#### [Deleting a Job]{#d1e1390}

Sending a HTTP DELETE to a Job resource destroys that job, with the
meaning noted in the definition of the Job object, above. No other
resource of the UWS may be directly deleted by the client. The response
to this request must have code 303 "See other" and the Location header
of the response must point to the Job List at the /{jobs} URI.

Posting a request with a parameter ACTION=DELETE to the Job also
destroys the job, the response being as for a deletion. This action
supports web browsers which typically cannot send DELETE requests.

#### [Changing the Destruction Time]{#d1e1402}

The Destruction Time may be changed by POSTing to
/{jobs}/{job-id}/destruction. In this case, the body of the posted
request is of type *application/x-www-form-urlencoded* [and contains the
parameter named DESTRUCTION whose value is the new destruction time in
ISO8601 format; i.e. this request is what an HTML form
sends.]{style="font-weight: medium"}

The response to this request must have code 303 "See other" and the
Location header of the response must point to the /{jobs}/{job-id} URI
so that the client receives the value that the service has actually set
the Destruction Time to within the Job summary response. The service may
override the requested Destruction Time and substitute a value of its
choosing e.g. a job owner may have reached his storage quota and so the
service only allows further data to be stored for shorter times than
requested.

#### [Changing the Execution Duration]{#d1e1420}

The Execution Duration may be changed by POSTing to
/{jobs}/{job-id}/executionduration. In this case, the body of the posted
request is of type *application/x-www-form-urlencoded* [and contains the
parameter named EXECUTIONDURATION whose value is the new
executionduration in seconds.]{style="font-weight: medium"}

The response to this request must have code 303 "See other" and the
Location header of the response must point to the /{jobs}/{job-id} so
that the client receives the value that the service has actually set the
Execution Duration to. The service may to override the request and
substitute a value of its choosing

#### [Starting a Job]{#d1e1439}

A job may be started by POSTing to the /{jobs}/{job-id}/phase URI. The
POST contains a single parameter PHASE=RUN which instructs the UWS to
attempt to start the job. The response to this request must have code
303 "See other" and the Location header of the response must point to
the /{jobs}/{job-id} URI so that the client receives the phase that the
job has been set to. Typically a UWS will put a job into a QUEUED state
on receipt of this command, but depending on how busy the server is, the
job might be put almost immediately (and without client intervention)
into an EXECUTING state.

#### [Aborting a Job]{#d1e1448}

A job may be aborted by POSTing to the /{jobs}/{job-id}/phase URI. The
POST contains a single parameter PHASE=ABORT which instructs the UWS to
attempt to abort the job. Aborting a job has the effect of stopping a
job executing, but the resources associated with a job remain intact.
The response to this request must have code 303 "See other" and the
Location header of the response must point to the /{jobs}/{job-id} URI
so that the client receives the phase that the job has been set to.



[]{.section}

#### [Message pattern]{#d1e708}

The REST binding results in the message pattern shown in figure 2.

*Illustration 2: Typical calling sequence for the REST binding of UWS*

![rest message
pattern](Sequence_Diagram__UWS__Rest_Message_Pattern__Rest_Message_Pattern__Rest_Message_Pattern.png){#graphics3
width="100%"}

Note that UWS 1.1 introduces a blocking behavior on the polling (step 11
in the diagram) that is described further in section
[[#blocking](#blocking)]{.xref}[.\
]{.section}



# [Security Considerations (normative)]{#security}

A UWS should follow IVOA standards for security
\[[std:ssoauth](#std:ssoauth)\] if it is desired that a non-public UWS
be created. It is possible to imagine many different authorization
policies that might be employed in an authenticated UWS, where
particular groups of users have different permissions to create and view
different types of jobs. A full discussion of such authorization
policies is beyond the scope of this document, but a UWS should behave
as described in section [[#RESTbinding](#RESTbinding)]{.xref} for any
individual authenticated user, although it is clear that a user without
sufficient privileges might only obtain a restricted list of jobs within
the joblist at /{jobs}. Any attempt to retrieve a job for which the user
does not have sufficient privilege should result in a 403 Forbidden HTTP
status being returned.

When an authentication mechanism is used in the UWS, then the
implementation should set the owner object to the identity obtained by
the authentication.

# [Applications of UWS (informative)]{#ApplicationsOfUWS}

The UWS pattern leaves undefined two essential parts of the service
contract: the content that must be posted to create a job; and the
pattern of results made available by a completed job. An application of
UWS completes a service contract by defining these matters.

There follow some use cases applying the UWS pattern. The descriptions
are neither formal nor complete. The intention is to show a range of
ways that the pattern can be applied without burdening the reader with
the level of detail needed for a standard implementation.

Any of these cases could be worked up into a full IVOA standard by
formalizing the description, adding detail and generally making the
specification more exact and complete.

## [Image service with data staging]{#Imageservice}

Consider a service that computes images from archive data. The
computation takes significant time, so the service is asynchronous. The
service keeps the computed images in its own storage until the user
downloads them; this is essentially the model of SIAP
\[[std:siap](#std:siap)\].

The asynchronous image-service is a logical extension of a synchronous
SIA service. Therefore it uses the REST binding of UWS.

The parameters for posting a new job are as for SIAP 1.0:

- POS, the position on the sky to be searched.

- SIZE, the size of the search box.

- FORMAT: the type of images to be computed.

Particular implementations are free to add extra parameters.

These parameters are posted in a document of type
*application/x-www-form-urlencoded*[: i.e. they can be sent from an HTML
form.]{style="font-style: normal"}

The images generated by the job are accessible as results. Each image
has its own URI and can be downloaded over HTTP at any time until the
destruction time of the job. The URIs for the images may be discovered
from the Results List in the normal UWS way.

SIAP 1.0 produces, for each query, a table of metadata describing the
images. The asynchronous image-service produces a table to the same
schema as a result with a fixed identifier, called "table".

[Image results are added to the results list, and to the "table" result,
as they are generated. Hence, a client that polls the service can
discover, download and use some of the images before the job is
finished. ]{style="font-style: normal"}If the client is satisfied with
these early images, the client can cancel the rest of the job by
destroying the job. However, destroying the job deletes the cached
images so the client has to download them *first*.

## [ADQL service with cursor]{#ADQLservice}

ADQL \[[std:adql](#std:adql)\] can serve as a JDL. Consider an ADQL
service that supports long-running queries as asynchronous operations.
In general, the results of the query may be a large set of data. They
may be too large to download comfortably. We might like to cache these
results on the service and to operate a cursor, drawing down from the
resource a few rows of the table at a time.

The parameters of a job are as follows:

- ADQL: the query text

- FORMAT: the format for the results

These parameters are posted in a document of type
*application/x-www-form-urlencoded*[: i.e. they can be sent from an HTML
form.]{style="font-style: normal"}

A successful query generates the following results:

- *table*: the whole result set as one file resource.

- *header*: the metadata for the output table.

- *cursor*: a selection of rows of output.

The *cursor* result is parameterised by the query parameters FIRST and
LAST in the query string of its URI: these parameters state the index of
the first and last row to be returned; e.g.

http://whatever.org/adlqService/results/cursor?FIRST=1&LAST=100

If the parameters are missing, the service decides which rows to return.

## [Parameterised applications]{#ParameterizedApplications}

There is a class of applications on which a job may be defined by a list
of simple parameters. "Simple" here means unstructured: a scalar value
such as a number, a string of text or a boolean value. If the parameters
are allowed to be file name, so that structured data are passed
indirectly, then the class of applications is very large indeed. Almost
any non-interactive application can be driven in this way.

Turning each application of choice into a service (with or without UWS
semantics) would be onerous. However, if the application's interface is
entirely characterized, through the JDL, in terms of typed input and
output parameters, then one service contract will work for all the
applications and a single implementation of the contract can be reused
for all cases.

AstroGrid's Common Execution Architecture (CEA)
\[[harrison05](#harrison05)\] works in this way. It has just one service
contract for all applications (including ADQL services; the ADQL query
is passed in the list of parameters). It has four implementations, one
for each of the possible interfaces between the service and a kind of
job (jobs can be implemented with Java classes, command-line
applications, HTTP-get services or JDBC databases). CEA also specifies
stateful, asynchronous services and makes use of VOSpace.

Consider a CEA reworked to use the UWS pattern for consistency with
other (future) IVOA standards. Call it CEA v2 to distinguish it from CEA
v1 as currently maintained by AstroGrid. For this example, consider the
particular kind of CEA service that runs applications supplied as
executable binaries.

A binary application-server has a library of applications co-located
with its service and defined in the service configuration set by the
service provider. It does not accept code from the client for local
execution.

The JDL in CEA v2 is similar to that in CEA v1. It is a formal XML
vocabulary for expressing choice of application and parameter lists
\[[std:vocea](#std:vocea)\]. Parameters may be inputs or outputs of the
job.

To start a job, a document in this JDL is posted to the UWS. The
document is sent in its native MIME-type, application/xml, so this is
not an interface that can be driven directly from an HTML form, although
it can be driven from the other markup such as XForms
technology\[[std:xform](#std:xform)\].

The results of the job depend on the choice of application. They are all
results whose identifiers and types are defined in the definition of the
application. That application-definition is registered, so the client
knows before running the job what results to expect.

CEA input-parameters may be indirect: i.e. they may refer to data in
on-line storage. In this case, the JDL document contains the URIs for
those data objects Alternatively, the parameters may be direct, in which
case the JDL contains the actual value of the parameters.

Similarly, CEA results may be made indirect. In this case, the results
are named as parameters in the JDL where the values are the URIs to
which the results are delivered. The application server can then stream
the results to the specified destination as they become available and
need not cache them locally. If a job result is indirect, then the
server can choose whether or not to keep a local copy. If it chooses not
to cache locally, then the result URI in the UWS is set to the external
location named in the URI.

# [Implementing a Synchronous Service on top of UWS (informative)]{#SynchronousService}

Whilst the provision of synchronous services is not one of the design
aims of the UWS pattern, there is clearly a desire in second generation
IVOA services still to allow a simple synchronous calling pattern to be
available to simple clients. What follows is a recommended recipe for
putting a synchronous facade on UWS;

It is assumed that the core of the service does provide a true UWS
compliant set of endpoints rooted at /async (equivalent to the /{jobs}
endpoint in the nomenclature used above). The desired synchronous
service is to be rooted at /sync.

1.  The job is started by either a GET (for compatibility with existing
    IVOA standards) or a POST (preferably) of form encoded parameters to
    the /sync endpoint.

2.  Internally the service creates a job in the standard UWS system with
    the given parameters and sets the PHASE to RUN, noting the returned
    job identifier which we will call {job-id}. The /sync endpoint then
    responds with a STATUS 303 (redirection) response to the URL
    /sync/{job-id}.

3.  The /sync/{job-id} endpoint then blocks until it detects that the
    underlying job has finished at which point it responds with a STATUS
    303 (redirection) to the /{jobs}/{job-id}/results/mainresult URL,
    where "mainresult" is the name of the primary result of the job.

In this way the service appears to be a synchronous to the original
client -- assuming it obeys standard HTTP redirection semantics, so a
simple client like a web browser could obtain the result with a single
"click". At the same time a more sophisticated, UWS aware, client could
control the same job from the standard /{jobs} endpoint -- indeed if the
synchronous call timed out for some reason, then it would be possible
for the original client to retrieve the results by looking at the
/{jobs}/{job-id} URL tree, because it could make the association of the
job-Id from the URL it receives in step 2 above.

The purely synchronous client is restricted compared with the full UWS
pattern in that there can only be one result directly returned to the
client, as noted in stage 3 above. This is usually not a problem for
compatibility with existing version 1.0 DAL services as they typically
return a single VOTable containing references to the desired data.

\appendix
# Appendices{#Appendices -}

# [Updates from previous versions]{#Updates}

## [At Version 0.5]{#d1e1112}

- changed the POST parameter names to be the same as the resource paths.
- added synchronous section.
- updated SOAP binding section

## [At Version 1.0]{#d1e1775}

- Removed all SOAP binding.
- Added parameterList
- Added ownerId and jobId as subsidiary job object

## [At Version 1.1]{#ver11}

This version is intended to clarify use, and add a small number of
facilities that should not break existing 1.0 clients. The enhancements
that have been added are

- Informative section on how to start a job in a running state -
  [[#jobCreation](#jobCreation)]{.xref}
- Added the ability to filter on the job list -
  [[#jobList](#jobList)]{.xref}
- Added a new phase \"ARCHIVED\" -
  [[#ExecutionPhase](#ExecutionPhase)]{.xref} and
  [[#jobList](#jobList)]{.xref}
- Added blocking behaviour to allow \"slow poll\" by clients -
  [[#blocking](#blocking)]{.xref}.
- Added optional size and mime-type attributes to the
  [ResultReference]{.xmlelement} - [[#resultList](#resultList)]{.xref}
- Added a version attribute to UWS responses -
  [[#versioning](#versioning)]{.xref}
- Added the creationTime property which represents the instant that a
  job is created - Appendix [[#UWSSchema](#UWSSchema)]{.xref}
- Added optional runId, ownerId and creationTime elements to the job
  list - [[#jobList](#jobList)]{.xref}
- Clarified timezone handling - [[#resourceuri](#resourceuri)]{.xref}

# [UWS Schema]{#UWSSchema}

Note that this schema can be found on-line at
<http://www.ivoa.net/xml/UWS/v1.0> (i.e. the target namespace can also
be used as a URL for the schema.) This location should represent the
definitive source, the schema is reproduced below only for completeness
of this document.

<!-- this does not use listings in latex unless --syntax-highlighting="idiomatic" -->
<!-- FIXME - need font smaller for latex -->
```{.xml include="UWS.xsd" fontsize="\small" }
```


# References{#References -}


[\[std:rfc2119\] Bradner, S.]{#std:rfc2119}

[Key words for use in RFCs to Indicate Requirement
Levels](http://www.ietf.org/rfc/rfc2119.txt), IETF RFC 2119, 1997

[\[std:xform\] John M. Boyer, editor.]{#std:xform}

[Xforms 1.1](http://www.w3.org/TR/xforms11/), 2007.

[\[std:http\] R. Fielding, J. Gettys, J. Mogul, H. Frystyk, L. Masinter,
P. Leach, and T. Berners-Lee.]{#std:http}

[Hypertext transfer protocol \--
http/1.1](http://www.w3.org/Protocols/rfc2616/rfc2616.html). {rfc2616},
June 1999.

[\[std:vospace\] Matthew Graham, Dave Morris, and Guy
Rixon.]{#std:vospace}

[Vospace specification](http://www.ivoa.net/Documents/VOSpace/). {IVOA
Recommendation}, 2009.

[\[std:tap\] Patrick Dowler, Guy Rixon, Doug Tody.]{#std:tap}

[Table Access Protocol](http://www.ivoa.net/Documents/TAP/). {IVOA
Recommendation}, 2010.


[\[fielding00\] Roy Thomas Fielding.]{#fielding00}

[*Architectural Styles and the Design of Network-based Software
Architectures*](http://www.ics.uci.edu/~fielding/pubs/dissertation/top.htm).
PhD thesis, University of California, Irvine, 2000.

[\[std:soap\] Don Box, David Ehnebuske, Gopal Kakivaya, Andrew Layman,
Noah Mendelsohn, Henrik Frystyk Nielsen, Satish Thatte, and Dave
Winer.]{#std:soap}

[Simple object access protocol (soap)
1.1](http://www.w3.org/TR/2000/NOTE-SOAP-20000508/), 2000.

[\[std:iso8601\] ISO 8601:2004 Data elements and interchange formats -
Information interchange - Representation of dates and
times]{#std:iso8601}

International Organization for Standardization, 2004.

[\[std:ssoauth\] {Grid and Web Services Working Group}, Guy Rixon and
Matthew Graham, editors.]{#std:ssoauth}

[IVOA single-sign-on profile: Authentication mechanisms version
1.01](http://www.ivoa.net/Documents/latest/SSOAuthMech.html), 2008.

[\[harrison05\] P. Harrison.]{#harrison05}

[A proposal for a common execution
architecture](http://www.ivoa.net/Documents/latest/CEA.html). {IVOA
Note}, May 2005.

[\[std:vocea\] Paul Harrison.]{#std:vocea}

VOCEA - an xml schema for registering cea.

[\[sextractor\]
http://astromatic.iap.fr/software/sextractor/.]{#sextractor}

[SExtractor](http://astromatic.iap.fr/software/sextractor/). \[Online\].

[\[std:adql\] Iñaki Ortiz, Jeff Lusted, Pat Dowler, Alexander Szalay,
Yuji Shirasaki, Maria A. Nieto-Santisteba, Masatoshi Ohishi, William
O\'Mullane, Pedro Osuna, the VOQL-TEG, and the VOQL Working Group, Pedro
Osuna and Iñaki Ortiz, editors.]{#std:adql}

[IVOA astronomical data query
language](http://www.ivoa.net/Documents/latest/ConeSearch.html). {IVOA
Recommendation}, 2008.

[\[std:siap\] Doug Tody and Ray Plant, Paul Harrison,
editor.]{#std:siap}

[Simple image access
specification](http://www.ivoa.net/Documents/latest/SIA.html). {IVOA
Recommendation}, 2009.

[\[std:scs\] Roy Williams, Robert Hanisch, Alex Szalay, and Raymond
Plante, Raymond Plante, editor.]{#std:scs}

[Simple cone
search](http://www.ivoa.net/Documents/latest/ConeSearch.html). {IVOA
Recommendation}, 2008.

[\[std:vosi\] {Grid and Web Services Working Group}, Guy Rixon and
Matthew Graham, editors.]{#std:vosi}

[IVOA Support Interfaces Version
1.0](http://www.ivoa.net/documents/VOSI/), 2008.

[\[std:regext\] Paul Harrison, Douglas Burke, Ray Plante, Guy Rixon and
Dave Morris]{#std:stdregext}

[StandardsRegExt: a VOResource Schema Extension for Describing IVOA
Standards, Version 1.0](http://www.ivoa.net/Documents/StandardsRegExt/),
2012.

