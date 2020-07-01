{{ define "title" }}
<div class="container">
    <div class="content-center title-container">
        <h1 class="title">News</h1>
    </div>
</div>
{{ end }}

{{ define "body" }}
<div class="row">
    <div class="col-md-8 ml-auto mr-auto">
    {{ .Content }}
    </div>   
  </div>
{{ end }}  
